# lib/shiboru/railtie.rb
# frozen_string_literal: true

require "rails/railtie"

module Shiboru
  class Railtie < Rails::Railtie
    generators do
      require_relative "../generators/shiboru/install/install_generator"
      require_relative "../generators/shiboru/filter/filter_generator"
    end
  end
end
