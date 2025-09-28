# frozen_string_literal: true

module Shiboru
  class ParamParser
    RESERVED = %w[ordering page page_size limit offset].freeze

    def initialize(params)
      @raw = params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : params.to_h
    end

    def filters
      @raw.each_with_object([]) do |(k, v), acc|
        next if RESERVED.include?(k.to_s)
        next if v.nil? || (v.respond_to?(:empty?) && v.empty?)

        path = k.to_s.split("__")
        op   = Shiboru::Operators::DEFAULT.key?(path.last) ? path.pop : "eq"
        field = path.pop
        assoc = path

        acc << { assoc: assoc, field: field, op: op, value: v }
      end
    end

    def ordering
      (@raw["ordering"] || "").to_s.split(",").map(&:strip).reject(&:blank?)
    end

    def pagination
      if @raw.key?("page") || @raw.key?("page_size")
        {
          mode: :page,
          page: [@raw["page"].to_i, 1].max,
          page_size: clamp((@raw["page_size"] || @raw["limit"] || 25).to_i)
        }
      else
        {
          mode: :offset,
          limit: clamp((@raw["limit"] || 25).to_i),
          offset: [(@raw["offset"] || 0).to_i, 0].max
        }
      end
    end

    private

    def clamp(n)
      max = (ENV["API_MAX_LIMIT"] || 100).to_i
      n = 25 if n <= 0
      [n, max].min
    end
  end
end
