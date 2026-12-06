require "fileutils"
require "json"
require "rbconfig"

module Bundler
  module Picoruby
    LIB = File.expand_path("../../picoruby/lib", __dir__)
    STDLIB_KEYS = %w[sitelibdir sitearchdir sitedir vendorlibdir vendorarchdir vendordir rubylibdir rubyarchdir].freeze
    FEATURES = %w[rubygems thread process_system].freeze

    def self.write(dir, gem_dirs:, requires:)
      FileUtils.mkdir_p(dir)
      File.write(File.join(dir, "rbconfig.json"), rbconfig_json)
      File.write(File.join(dir, "setup.rb"), setup_source(dir, gem_dirs, requires))
    end

    def self.rbconfig_json
      JSON.generate(
        "TOPDIR" => RbConfig::TOPDIR,
        "DESTDIR" => RbConfig::DESTDIR,
        "CONFIG" => RbConfig::CONFIG,
        "MAKEFILE_CONFIG" => RbConfig::MAKEFILE_CONFIG,
        "GEM" => { "VERSION" => Gem::VERSION, "path" => Gem.path, "default_dir" => Gem.default_dir }
      )
    end

    def self.gem_dirs(specs)
      specs.reject { |spec| spec.name == "bundler" }.map(&:full_require_paths).reverse.flatten
    end

    def self.requires(dependencies, specs)
      native = specs.to_h { |spec| [spec.name, !spec.extensions.empty?] }
      dependencies.select(&:should_include?).flat_map do |dep|
        Array(dep.autorequire || dep.name).map do |file|
          [dep.name, dep.groups.map(&:to_s), (file == true ? dep.name : file), dep.autorequire.nil?, native.fetch(dep.name, false)]
        end
      end
    end

    def self.setup_source(dir, gem_dirs, requires)
      load_path = gem_dirs.select { |path| File.directory?(path) }.uniq + STDLIB_KEYS.map { |key| RbConfig::CONFIG.fetch(key) }
      <<~RUBY
        module PicorubyBundler
          DIR = #{dir.inspect}
          LIB = #{LIB.inspect}
          REQUIRES = [
        #{requires.map { |entry| "    #{entry.inspect}," }.join("\n")}
          ]
        end
        $LOAD_PATH.unshift(PicorubyBundler::LIB)
        #{load_path.map { |path| "$LOAD_PATH << #{path.inspect}" }.join("\n")}
        #{FEATURES.map { |feature| "require #{feature.inspect}" }.join("\n")}
        ENV["RACKUP_HANDLER"] ||= "picoruby"
      RUBY
    end
  end
end
