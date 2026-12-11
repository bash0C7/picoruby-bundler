require_relative "check"
ENV["BUNDLE_GEMFILE"] = File.join(__dir__, "bundler_require_fixtures/Gemfile") if RUBY_ENGINE == "ruby"
require "bundler/setup"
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

fixtures = File.join(__dir__, "bundler_require_fixtures")
bundled = %w[bigdecimal brq-nofile brq-slash brqbroken brqexplicit brqnone brqplain brqraising brqskip bundler date picoruby-polyfill]
plain = Gem.loaded_specs.fetch("brqplain")
plain_dir = File.join(fixtures, "brqplain")

def show(spec, reader)
  value = spec.public_send(reader)
  value = value.to_s if value.is_a?(Gem::Requirement) || value.class.name == "Pathname"
  value = value.map(&:to_s) if reader.end_with?("dependencies")
  puts "#{spec.full_name} #{reader} #{value.inspect}"
end

check("Gem.loaded_specs holds the bundle's gems", bundled) { Gem.loaded_specs.keys.select { |name| bundled.include?(name) }.sort }
check("Gem.loaded_specs does not hold a gem outside the bundle", [false, false]) { [Gem.loaded_specs.key?("multi_json"), Gem.loaded_specs.key?("json")] }
check("Gem.loaded_specs maps each name to its spec", true) { Gem.loaded_specs.all? { |name, spec| spec.name == name } }
check("Gem.loaded_specs[] of a gem outside the bundle", nil) { Gem.loaded_specs["multi_json"] }
puts "Gem.loaded_specs versions #{bundled.map { |name| [name, Gem.loaded_specs.fetch(name).version.to_s] }.inspect}"

{
  "name" => "brqplain",
  "version" => Gem::Version.new("0.0.1"),
  "full_name" => "brqplain-0.0.1",
  "original_name" => "brqplain-0.0.1",
  "spec_name" => "brqplain-0.0.1.gemspec",
  "platform" => "ruby",
  "original_platform" => "ruby",
  "summary" => "Fixture for the Bundler.require test",
  "description" => nil,
  "authors" => ["picoruby-bundler"],
  "author" => "picoruby-bundler",
  "email" => nil,
  "homepage" => nil,
  "licenses" => ["MIT"],
  "license" => "MIT",
  "metadata" => {},
  "executables" => [],
  "executable" => nil,
  "extensions" => [],
  "bindir" => "bin",
  "require_paths" => ["lib"],
  "raw_require_paths" => ["lib"],
  "require_path" => "lib",
  "full_require_paths" => [File.join(plain_dir, "lib")],
  "full_gem_path" => plain_dir,
  "gem_dir" => plain_dir,
  "bin_dir" => File.join(plain_dir, "bin"),
  "loaded_from" => File.join(plain_dir, "brqplain.gemspec"),
  "gems_dir" => File.join(fixtures, "gems"),
  "base_dir" => fixtures,
  "spec_dir" => File.join(fixtures, "specifications"),
  "spec_file" => File.join(fixtures, "specifications", "brqplain-0.0.1.gemspec"),
  "dependencies" => [],
  "runtime_dependencies" => [],
  "development_dependencies" => [],
  "default_gem?" => false,
  "activated?" => true,
  "activated" => true,
  "stubbed?" => false
}.each { |reader, expected| check("Gem::Specification##{reader} of brqplain", expected) { plain.public_send(reader) } }
check("Gem::Specification#extension_dir of brqplain", File.join(plain.extensions_dir, "brqplain-0.0.1")) { plain.extension_dir }
check("Gem::Specification#extensions_dir of brqplain", File.join(fixtures, "extensions")) { File.dirname(File.dirname(plain.extensions_dir)) }
check("Gem::Specification#required_ruby_version of brqplain", [">= 0"]) { plain.required_ruby_version.as_list }
check("Gem::Specification#required_rubygems_version of brqplain", [">= 0"]) { plain.required_rubygems_version.as_list }
check("Gem::Specification#bin_file of brqplain", File.join(plain_dir, "bin", "tool")) { plain.bin_file("tool") }
check("Gem::Specification#satisfies_requirement? of brqplain", [true, false, false]) { [plain.satisfies_requirement?(Gem::Dependency.new("brqplain", ">= 0.0.1")), plain.satisfies_requirement?(Gem::Dependency.new("brqplain", ">= 1")), plain.satisfies_requirement?(Gem::Dependency.new("brqnone", ">= 0"))] }
check("Gem::Specification#sort_obj of brqplain", ["brqplain", Gem::Version.new("0.0.1"), -1]) { plain.sort_obj }
check("Gem::Specification#name_tuple of brqplain", Gem::NameTuple.new("brqplain", Gem::Version.new("0.0.1"), "ruby")) { plain.name_tuple }
check("Gem::Specification#to_s of brqplain", "#<Gem::Specification name=brqplain version=0.0.1>") { plain.to_s }
check("Gem::Specification#to_spec of brqplain", true) { plain.to_spec.equal?(plain) }
check("Gem::Specification#to_spec of an installed gem is the spec lookups return, not activated", [true, false, false]) do
  installed = Gem.loaded_specs.fetch("bigdecimal")
  [installed.to_spec.equal?(Gem::Specification.find_by_name("bigdecimal")), installed.to_spec.activated?, installed.to_spec.to_spec.equal?(installed)]
end
check("Gem::Specification#<=> orders by name", [1, -1, 0]) { [plain <=> Gem.loaded_specs.fetch("brqnone"), plain <=> Gem.loaded_specs.fetch("brqraising"), plain <=> plain] }
check("Gem::Specification#== compares name, version and platform", [true, false]) { [plain == Gem::Specification.find_by_name("brqplain"), plain == Gem.loaded_specs.fetch("brqnone")] }
check("Gem::Specification#hash is the same for equal specs", true) { plain.hash == Gem::Specification.find_by_name("brqplain").hash }

%w[brqplain bigdecimal json net-http picoruby-polyfill bundler].each do |name|
  spec = Gem::Specification.find_by_name(name)
  %w[name version platform original_platform summary description authors email homepage licenses metadata executables extensions bindir require_paths raw_require_paths full_require_paths full_gem_path gem_dir gems_dir base_dir spec_dir spec_file extension_dir extensions_dir loaded_from bin_dir full_name original_name spec_name default_gem? activated? required_ruby_version required_rubygems_version dependencies runtime_dependencies development_dependencies author license executable require_path name_tuple sort_obj to_s stubbed?].each { |reader| show(spec, reader) }
end

all_names = Gem::Specification.each.map(&:full_name)
puts "Gem::Specification.each #{all_names.inspect}"
check("Gem::Specification.each lists the bundle's gems", bundled) { (Gem::Specification.each.map(&:name) & bundled).sort }
check("Gem::Specification.each lists a default gem outside the bundle", true) { Gem::Specification.each.any? { |spec| spec.name == "json" && spec.default_gem? && !spec.activated? } }
check("Gem::Specification.each without a block", Enumerator) { Gem::Specification.each.class }
check("Gem::Specification.each with a block", Array) { Gem::Specification.each { |spec| spec }.class }
check("Gem::Specification.all is the list each yields", all_names) { Gem::Specification.all.map(&:full_name) }
check("Gem::Specification.stubs is the list each yields", all_names) { Gem::Specification.stubs.map(&:full_name) }
check("Gem::Specification._all is the list each yields", all_names) { Gem::Specification._all.map(&:full_name) }
check("Gem::Specification.all_names", all_names) { Gem::Specification.all_names }
check("Gem::Specification.dirs", Gem.path.map { |path| File.join(path, "specifications") }) { Gem::Specification.dirs }
check("Gem::Specification.stubs_for a gem in the bundle", ["brqplain-0.0.1"]) { Gem::Specification.stubs_for("brqplain").map(&:full_name) }
check("Gem::Specification.stubs_for a gem outside the bundle", []) { Gem::Specification.stubs_for("multi_json") }
check("Gem::Specification.find_all_by_name a gem in the bundle", ["brqplain-0.0.1"]) { Gem::Specification.find_all_by_name("brqplain").map(&:full_name) }
check("Gem::Specification.find_all_by_name with a requirement it meets", ["brqplain-0.0.1"]) { Gem::Specification.find_all_by_name("brqplain", ">= 0.0.1", "< 1").map(&:full_name) }
check("Gem::Specification.find_all_by_name with a requirement it does not meet", []) { Gem::Specification.find_all_by_name("brqplain", ">= 1") }
check("Gem::Specification.find_all_by_name a gem outside the bundle", []) { Gem::Specification.find_all_by_name("multi_json") }
check("Gem::Specification.find_all_by_name a gem outside the bundle has none", false) { Gem::Specification.find_all_by_name("multi_json").any? }
check("Gem::Specification.find_all_by_name a gem of the bundle returns its loaded spec", true) { Gem::Specification.find_all_by_name("brqplain").first.equal?(plain) }
check("Gem::Specification.find_all_by_name a default gem", true) { Gem::Specification.find_all_by_name("json").map(&:name) == ["json"] }
check("Gem::Specification.find_by_name a gem in the bundle", "brqplain-0.0.1") { Gem::Specification.find_by_name("brqplain").full_name }
check("Gem::Specification.find_by_name with a requirement", "brqplain-0.0.1") { Gem::Specification.find_by_name("brqplain", ">= 0.0.1").full_name }
check("Gem::Specification.find_by_name a default gem", "json") { Gem::Specification.find_by_name("json").name }
missing_tail = "Checked in 'GEM_PATH=#{Gem.path.join(File::PATH_SEPARATOR)}' , execute `gem env` for more information"
check_raises("Gem::Specification.find_by_name a gem outside the bundle", Gem::MissingSpecError, "Could not find 'multi_json' (>= 0) among #{Gem::Specification.stubs.size} total gem(s)\n#{missing_tail}") { Gem::Specification.find_by_name("multi_json") }
check_raises("Gem::Specification.find_by_name a requirement no version meets", Gem::MissingSpecVersionError, "Could not find 'brqplain' (>= 9) - did find: [brqplain-0.0.1]\n#{missing_tail}") { Gem::Specification.find_by_name("brqplain", ">= 9") }
check("Gem::Specification.find_all_by_full_name", [["brqplain-0.0.1"], []]) { [Gem::Specification.find_all_by_full_name("brqplain-0.0.1").map(&:full_name), Gem::Specification.find_all_by_full_name("brqplain-9")] }
check("Gem::Specification.find_by_full_name", ["brqplain-0.0.1", nil]) { [Gem::Specification.find_by_full_name("brqplain-0.0.1").full_name, Gem::Specification.find_by_full_name("brqplain-9")] }
latest = Gem::Specification.latest_specs.map(&:full_name)
puts "Gem::Specification.latest_specs #{latest.inspect}"
check("Gem::Specification.latest_specs has one spec per name", true) { latest.size == Gem::Specification.each.map(&:name).uniq.size }
check("Gem::Specification.latest_specs with prereleases", latest) { Gem::Specification.latest_specs(true).map(&:full_name) }
check("Gem::Specification.latest_spec_for", ["brqplain-0.0.1", nil]) { [Gem::Specification.latest_spec_for("brqplain").full_name, Gem::Specification.latest_spec_for("multi_json")] }
check("Gem.location_of_caller", [__FILE__, __LINE__]) { Gem.location_of_caller(0) }
check("Gem.rubygems_version", Gem::Version.new(Gem::VERSION)) { Gem.rubygems_version }

check_finish
