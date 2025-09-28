# frozen_string_literal: true

# A registry to map models to their corresponding FilterSet classes.
module Shiboru
  # Usage:
  #   Shiboru::Registry.for_model(User) # => UserFilter (if UserFilter exists)
  #   Shiboru::Registry.for_model(Post) # => PostFilter (if PostFilter exists)
  #   Shiboru::Registry.for_model(Admin::User) # => Admin::UserFilter (if it exists)
  #   Shiboru::Registry.for_model(NonExistentModel) # => nil (if NonExistentModelFilter doesn't exist)
  class Registry
    @cache = {}

    class << self
      # Given a model class, find its corresponding FilterSet class.
      # Automatically maps model names to filter class names by appending "Filter".
      # Results are cached to improve performance on subsequent calls.
      #
      # @param klass [Class] The model class to find a FilterSet for
      # @return [Class, nil] The corresponding FilterSet class, or nil if not found
      #
      # Examples:
      #   User -> UserFilter
      #   Profiles::User -> Profiles::UserFilter
      def for_model(klass)
        return @cache[klass] if @cache.key?(klass)

        filter_const_name = "#{klass.name}Filter"
        filter_klass = constantize_safe(filter_const_name)
        @cache[klass] = filter_klass
      end

      private

      def constantize_safe(str)
        names = str.split("::")
        names.shift if names.first && names.first.empty?
        constant = Object
        names.each do |name|
          return nil unless constant.const_defined?(name, false)

          constant = constant.const_get(name, false)
        end
        constant
      rescue NameError
        nil
      end
    end
  end
end
