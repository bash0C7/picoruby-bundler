Gem::Specification.new do |s|
  s.name = "probe"
  s.version = "1.0"
  s.summary = "Fixture for the Gem::Specification test"
  s.authors = ["picoruby-bundler"]
  s.licenses = ["MIT"]
  s.files = ["lib/probe.rb", "lib/probe_extra.rb", "exe/probe"]
  s.executables = ["probe"]
  s.bindir = "exe"
  s.require_paths = ["lib"]
  s.metadata = { "directory" => File.basename(__dir__), "file" => File.basename(__FILE__) }
  s.add_dependency "brqplain", ">= 0"
end
