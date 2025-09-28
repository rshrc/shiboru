# frozen_string_literal: true

require_relative "shiboru/version"

require "active_support"
require "active_support/core_ext"
require "active_record"

require "shiboru/version"
require "shiboru/operators"
require "shiboru/param_parser"
require "shiboru/registry"
require "shiboru/filter_set"
require "shiboru/controller"
require "shiboru/railtie"

module Shiboru
end
