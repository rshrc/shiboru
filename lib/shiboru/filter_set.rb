# frozen_string_literal: true

module Shiboru
  class FilterSet
    class << self
      attr_reader :_fields, :_related_fields, :_orderable, :_custom_filters

      # --- Sweet DSL ---
      def fields(*names)         = (@_fields ||= []).concat(names.flatten.map(&:to_s))
      def related_fields(*names) = (@_related_fields ||= []).concat(names.flatten.map(&:to_s))
      def orderable_fields(*names)= (@_orderable ||= []).concat(names.flatten.map(&:to_s))
      def filter(name, &blk) = (@_custom_filters ||= {}).store(name.to_s, blk)

      # Infer model from Filter class: Profiles::UserFilter -> Profiles::User
      def model
        @__inferred_model ||= begin
          base = name.sub(/Filter\z/, "")
          raise ArgumentError, "Filter class name must end with 'Filter' (got #{name})" if base == name

          constantize_chain(base)
        end
      end

      def fields_set    = @_fields&.to_set || model.column_names.to_set
      def related_set   = @_related_fields&.to_set || Set.new
      def orderable_set = @_orderable&.to_set || fields_set
      def custom_filters = @_custom_filters || {}

      private

      def constantize_chain(str)
        names = str.split("::")
        names.shift if names.first && names.first.empty?
        constant = Object
        names.each do |n|
          constant = constant.const_get(n)
        end
        constant
      rescue NameError => e
        raise ArgumentError, "Cannot infer model for #{name} -> #{str}: #{e.message}"
      end
    end

    DEFAULT_OPERATORS = Shiboru::Operators::DEFAULT

    def initialize(scope, params)
      @scope  = scope
      @params = Shiboru::ParamParser.new(params)
    end

    def call
      rel = apply_filters(@scope)
      rel = apply_ordering(rel)
      rel, meta = apply_pagination(rel)

      {
        "count" => meta[:count],
        "next" => meta[:next],
        "previous" => meta[:previous],
        "results" => rel
      }
    end

    private

    def apply_filters(scope)
      rel = scope

      @params.filters.each do |f|
        # custom named filter (?active=true)
        if self.class.custom_filters.key?(f[:field]) && f[:assoc].empty?
          rel = self.class.custom_filters[f[:field]].call(rel, f[:value], context: self)
          next
        end

        if f[:assoc].empty?
          next unless self.class.fields_set.include?(f[:field])

          qualified = "#{self.class.model.table_name}.#{f[:field]}"
          column    = self.class.model.columns_hash[f[:field]]
          value     = cast_value(f[:op], f[:value], column)
          sql, *b   = operator_for(f[:op]).call(qualified, value)
          rel       = rel.where([sql, *b])
        else
          rel = rel.left_outer_joins(f[:assoc].map(&:to_sym))
          target_klass = traverse_klass(self.class.model, f[:assoc])
          next unless related_allowed?(f[:assoc], f[:field], target_klass)

          qualified   = "#{target_klass.table_name}.#{f[:field]}"
          column      = target_klass.columns_hash[f[:field]]
          value       = cast_value(f[:op], f[:value], column)
          sql, *b     = operator_for(f[:op]).call(qualified, value)
          rel         = rel.where([sql, *b])
        end
      end

      rel
    end

    def apply_ordering(scope)
      orders = @params.ordering
      return scope if orders.empty?

      rel = scope
      orders.each do |token|
        dir   = token.start_with?("-") ? "DESC" : "ASC"
        token = token.delete_prefix("-")
        path  = token.split("__")
        field = path.pop
        assoc = path

        if assoc.empty?
          next unless self.class.orderable_set.include?(field)

          qualified = "#{self.class.model.table_name}.#{field}"
          rel = rel.order(Arel.sql("#{qualified} #{dir}"))
        else
          rel = rel.left_outer_joins(assoc.map(&:to_sym))
          target_klass = traverse_klass(self.class.model, assoc)
          next unless related_allowed?(assoc, field, target_klass)

          qualified = "#{target_klass.table_name}.#{field}"
          rel = rel.order(Arel.sql("#{qualified} #{dir}"))
        end
      end
      rel
    end

    def apply_pagination(scope)
      total = scope.except(:order).count(:all)
      pg    = @params.pagination

      if pg[:mode] == :page
        page = pg[:page]
        size = pg[:page_size]
        offset = (page - 1) * size
        next_page = (offset + size) < total ? page + 1 : nil
        prev_page = page > 1 ? page - 1 : nil
        [scope.limit(size).offset(offset), { count: total, next: next_page, previous: prev_page }]
      else
        limit = pg[:limit]
        offset = pg[:offset]
        next_offset = (offset + limit) < total ? (offset + limit) : nil
        prev_offset = offset > 0 ? [offset - limit, 0].max : nil
        [scope.limit(limit).offset(offset), { count: total, next: next_offset, previous: prev_offset }]
      end
    end

    # --- helpers ---
    def operator_for(op) = DEFAULT_OPERATORS[op] || DEFAULT_OPERATORS["eq"]

    def cast_value(op, raw, column)
      return raw if column.nil?

      case op
      when "in", "nin"
        arr = raw.is_a?(Array) ? raw : raw.to_s.split(",")
        arr.map { |v| cast_scalar(v, column) }
      when "range"
        a, b = if raw.is_a?(Array)
                 raw
               else
                 (raw.to_s.include?("..") ? raw.split("..", 2) : raw.split(",", 2))
               end
        [cast_scalar(a, column), cast_scalar(b, column)]
      else
        cast_scalar(raw, column)
      end
    end

    def cast_scalar(v, col)
      return v if v.nil?

      case col.type
      when :integer then v.to_i
      when :float, :decimal then v.to_f
      when :boolean then ActiveModel::Type::Boolean.new.cast(v)
      when :datetime, :timestamp then begin
        Time.zone.parse(v)
      rescue StandardError
        v
      end
      when :date then begin
        Date.parse(v)
      rescue StandardError
        v
      end
      else v
      end
    end

    def traverse_klass(root, assoc_chain)
      assoc_chain.reduce(root) do |klass, name|
        refl = klass.reflect_on_association(name.to_sym)
        raise ArgumentError, "Unknown association #{name} on #{klass.name}" unless refl

        refl.klass
      end
    end

    def related_allowed?(assoc_chain, field, target_klass)
      return target_klass.column_names.include?(field) if self.class.related_set.empty?

      token = (assoc_chain + [field]).join("__")
      self.class.related_set.include?(token)
    end
  end
end
