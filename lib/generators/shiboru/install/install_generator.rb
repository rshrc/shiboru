# frozen_string_literal: true

require "rails/generators"

module Shiboru
  module Generators
    # Usage:
    #   rails g shiboru:install
    #   rails g shiboru:install --pgtrgm
    #
    # Creates:
    #   config/initializers/shiboru.rb
    #   app/filters/.keep
    # Optionally:
    #   db/migrate/<timestamp>_enable_pg_trgm_extension.rb  (when --pgtrgm)
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      class_option :pgtrgm, type: :boolean, default: false,
                            desc: "Create a migration to enable pg_trgm (Postgres text search accel)"

      def create_initializer
        template "initializer.rb.tt", "config/initializers/shiboru.rb"
      end

      def ensure_filters_dir
        empty_directory "app/filters"
        create_file "app/filters/.keep" unless File.exist?("app/filters/.keep")
      end

      def create_pg_trgm_migration
        return unless options[:pgtrgm]

        unless defined?(ActiveRecord::Base)
          say_status :warn, "ActiveRecord not found; skipping pg_trgm migration", :yellow
          return
        end

        unless ActiveRecord::Base.connection.adapter_name.match?(/postg/i)
          say_status :warn, "Non-Postgres adapter detected; skipping pg_trgm migration", :yellow
          return
        end

        migration_template "enable_pg_trgm.rb.tt", "db/migrate/#{timestamp}_enable_pg_trgm_extension.rb"
      end

      private

      # Basic timestamp helper for migration filenames
      def timestamp
        Time.now.utc.strftime("%Y%m%d%H%M%S")
      end

      # Provide Rails' migration_template without inheriting from ActiveRecord::Generators::Base
      def migration_template(source, destination)
        template source, destination
      end
    end
  end
end
