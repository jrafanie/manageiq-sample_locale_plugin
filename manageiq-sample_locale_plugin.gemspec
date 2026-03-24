# coding: utf-8
lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'manageiq/sample_locale_plugin/version'

Gem::Specification.new do |spec|
  spec.name          = "manageiq-sample_locale_plugin"
  spec.version       = ManageIQ::SampleLocalePlugin::VERSION
  spec.authors       = ["ManageIQ Authors"]

  spec.summary       = "Sample Locale Plugin plugin for ManageIQ."
  spec.description   = "Sample Locale Plugin plugin for ManageIQ."
  spec.homepage      = "https://github.com/ManageIQ/manageiq-sample_locale_plugin"
  spec.license       = "Apache-2.0"

  spec.files         = `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^(test|spec|features)/}) }
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_development_dependency "manageiq-style"
  spec.add_development_dependency "simplecov",  ">= 0.21.2"
end
