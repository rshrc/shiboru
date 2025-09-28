# frozen_string_literal: true

require "rails/generators"

module Shiboru
  module Generators
    class FilterGenerator < Rails::Generators::NamedBase
      source_root File.expand_path("templates", __dir__)
      # Usage:
      #   rails g shiboru:filter UserFilter
      #   rails g shiboru:filter Profiles::UserFilter

      def create_filter
        template "filter.rb.tt", File.join("app/filters", class_path, "#{file_name}.rb")
      end

      private

      def file_name = name.demodulize.underscore
    end
  end
end
