require "rubygems/version"
require "rubygems/requirement"
require "rubygems/dependency"
require "rubygems/platform"
require "rubygems/errors"
require "rubygems/deprecate"
require "rubygems/basic_specification"
require "rubygems/specification_record"
require "rubygems/name_tuple"

module Gem
  class Specification < BasicSpecification
    READERS = %w[name summary description authors email homepage licenses metadata executables extensions bindir require_paths raw_require_paths full_require_paths full_gem_path gem_dir gems_dir base_dir spec_dir spec_file extension_dir extensions_dir loaded_from bin_dir full_name original_name spec_name].freeze

    attr_reader(*READERS)
    attr_reader :version, :platform, :original_platform, :required_ruby_version, :required_rubygems_version, :dependencies

    def initialize(record)
      READERS.each { |reader| instance_variable_set(:"@#{reader}", record.fetch(reader)) }
      @version = Gem::Version.new(record.fetch("version"))
      @platform = platform_of(record.fetch("platform"))
      @original_platform = record.fetch("original_platform")
      @required_ruby_version = Gem::Requirement.new(*record.fetch("required_ruby_version"))
      @required_rubygems_version = Gem::Requirement.new(*record.fetch("required_rubygems_version"))
      @dependencies = record.fetch("dependencies").map { |name, requirements, type| Gem::Dependency.new(name, *requirements, type.to_sym) }
      @default_gem = record.fetch("default_gem")
      @activated = record.fetch("activated")
      @stub = record.fetch("stub")
      @record = record
    end

    def activated?
      @activated
    end

    alias activated activated?

    def default_gem?
      @default_gem
    end

    def stubbed?
      false
    end

    def to_spec
      @to_spec ||= @stub ? self.class.new(@record.merge("stub" => false, "activated" => false)) : self
    end

    def author
      authors.first
    end

    def license
      licenses.first
    end

    def executable
      executables.first
    end

    def require_path
      require_paths.first
    end

    def runtime_dependencies
      dependencies.select { |dependency| dependency.type == :runtime }
    end

    def development_dependencies
      dependencies.select { |dependency| dependency.type == :development }
    end

    def bin_file(name)
      File.join(bin_dir, name)
    end

    def name_tuple
      Gem::NameTuple.new(name, version, original_platform)
    end

    def satisfies_requirement?(dependency)
      name == dependency.name && dependency.requirement.satisfied_by?(version)
    end

    def sort_obj
      [name, version, Gem::Platform.sort_priority(platform)]
    end

    def <=>(other)
      sort_obj <=> other.sort_obj
    end

    def ==(other)
      self.class === other && name == other.name && version == other.version && platform == other.platform
    end

    def hash
      name.hash ^ version.hash
    end

    def to_s
      "#<Gem::Specification name=#{name} version=#{version}>"
    end

    def platform_of(string)
      string == Gem::Platform::RUBY ? string : Gem::Platform.new(string)
    end
    private :platform_of

    extend Enumerable

    class << self
      def load_records(records)
        @all = records.map { |record| new(record) }
        @by_name = @all.group_by(&:name)
      end

      def all
        @all
      end

      alias stubs all
      alias _all all

      def each(&block)
        @all.each(&block)
      end

      def all_names
        @all.map(&:full_name)
      end

      def dirs
        Gem.path.map { |path| File.join(path, "specifications") }
      end

      def stubs_for(name)
        @by_name[name] || []
      end

      def find_all_by_name(name, *requirements)
        requirement = Gem::Requirement.create(*requirements)
        stubs_for(name).select { |spec| requirement.satisfied_by?(spec.version) }.map(&:to_spec)
      end

      def find_by_name(name, *requirements)
        dependency = Gem::Dependency.new(name, *(requirements.empty? ? Gem::Requirement.default : requirements))
        matches = find_all_by_name(name, dependency.requirement)
        if matches.empty?
          specs = stubs_for(name)
          raise Gem::MissingSpecError.new(name, dependency.requirement) if specs.empty?
          raise Gem::MissingSpecVersionError.new(name, dependency.requirement, specs)
        end
        matches.find(&:activated?) || matches.reject { |spec| spec.version.prerelease? }.first || matches.first
      end

      def find_all_by_full_name(full_name)
        @all.select { |spec| spec.full_name == full_name }.map(&:to_spec)
      end

      def find_by_full_name(full_name)
        @all.find { |spec| spec.full_name == full_name }&.to_spec
      end

      def latest_specs(prerelease = false)
        latest = {}
        @all.reverse_each do |spec|
          next if !prerelease && spec.version.prerelease?
          latest[spec.name] = spec
        end
        latest.values.sort_by(&:name)
      end

      def latest_spec_for(name)
        latest_specs(true).find { |spec| spec.name == name }
      end
    end
  end
end
