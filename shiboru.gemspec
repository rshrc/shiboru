# frozen_string_literal: true

require_relative "lib/shiboru/version"

Gem::Specification.new do |spec|
  spec.name = "shiboru"
  spec.version = Shiboru::VERSION
  spec.authors = ["Rishi Banerjee"]
  spec.email = ["rishieric91@gmail.com"]

  spec.summary = "A flexible filtering and pagination library for Ruby applications"
  spec.description = "Shiboru provides a clean and intuitive way to handle filtering, ordering, and pagination in Ruby applications.
  It automatically maps models to filter classes, parses HTTP parameters, and supports complex nested associations with various operators."
  spec.homepage = "https://github.com/rshrc/shiboru"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/rshrc/shiboru"
  spec.metadata["changelog_uri"] = "https://github.com/rshrc/shiboru/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
