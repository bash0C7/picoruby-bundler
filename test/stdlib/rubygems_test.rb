require_relative "check"
require "rubygems"
require "rbconfig"

puts "Gem::VERSION #{Gem::VERSION}"
puts "Gem.path #{Gem.path.inspect}"
puts "Gem.default_dir #{Gem.default_dir}"
check("Gem::VERSION shape", true) { Gem::VERSION.match?(/\A\d+\.\d+\.\d+\z/) }
check("Gem.path entries", true) { Gem.path.all? { |d| d.is_a?(String) && d.start_with?("/") } }
check("Gem.default_dir directory", true) { File.directory?(Gem.default_dir) }
check("Gem.ruby is a file", true) { File.file?(Gem.ruby) }
check("Gem.ruby is RbConfig.ruby", RbConfig.ruby) { Gem.ruby }
check("Gem.win_platform?", false) { Gem.win_platform? }
check("Gem.loaded_specs", Hash) { Gem.loaded_specs.class }

check("Kernel#gem returns a boolean", true) { [true, false].include?(gem("json")) }
check("Kernel#gem is private", false) { Object.new.respond_to?(:gem) }

check("Gem::Version#<=>", [-1, 0, 1]) { [Gem::Version.new("1.2") <=> Gem::Version.new("1.10"), Gem::Version.new("2.0") <=> Gem::Version.new("2"), Gem::Version.new("3.1") <=> Gem::Version.new("3.0.9")] }
check("Gem::Version#to_s", "8.2.0.alpha") { Gem::Version.new("8.2.0.alpha").to_s }
check("Gem::Version#prerelease?", [true, false]) { [Gem::Version.new("8.2.0.alpha").prerelease?, Gem::Version.new("8.2.0").prerelease?] }
check("Gem::Version#segments", [5, 1, 0]) { Gem::Version.new("5.1.0").segments }
check("Gem::Version#>=", [true, false]) { [Gem::Version.new("5.1.0") >= Gem::Version.new("5.1"), Gem::Version.new("5.0.9") >= Gem::Version.new("5.1")] }
check("Gem::Version.correct?", [true, false]) { [Gem::Version.correct?("1.2.3"), Gem::Version.correct?("junk")] }
check("Gem::Version#bump", "1.3") { Gem::Version.new("1.2.5").bump.to_s }

check_finish
