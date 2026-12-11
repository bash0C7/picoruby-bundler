require "rbconfig"

module Gem
  data = nil
  @spec_records = []
  File.open(File.join(PicorubyBundler::DIR, "rubygems.literals")) do |file|
    data = eval(file.gets)
    while (line = file.gets)
      @spec_records << eval(line)
    end
  end
  VERSION = data["VERSION"]
  data["constants"].each { |name, value| const_set(name, value) }
  WIN_PATTERNS = [/bccwin/i, /cygwin/i, /djgpp/i, /mingw/i, /mswin/i, /wince/i].freeze
  LOADED_SPECS_MUTEX = Thread::Mutex.new
  @path = data["path"]
  @default_dir = data["default_dir"]
  @loaded_specs = {}

  %w[rubygems rubygems/specification rubygems/defaults rubygems/win_platform].each { |feature| $LOADED_FEATURES << File.join(RUBYGEMS_DIR, "#{feature}.rb") }

  def self.path
    @path
  end

  def self.default_dir
    @default_dir
  end

  def self.ruby
    RbConfig.ruby
  end

  def self.win_platform?
    false
  end

  def self.loaded_specs
    @loaded_specs
  end

  def self.rubygems_version
    @rubygems_version ||= Gem::Version.new(VERSION)
  end

  def self.location_of_caller(depth = 1)
    caller[depth] =~ /(.*?):(\d+).*?$/i
    [$1, $2.to_i]
  end

  require "rubygems/deprecate"
  require "rubygems/exceptions"
  require "rubygems/target_rbconfig"
  require "rubygems/basic_specification"
  require "rubygems/stub_specification"
  require "rubygems/specification"
  Specification.load_records(@spec_records)
  Specification.each { |spec| @loaded_specs[spec.name] = spec if spec.activated? }

  autoload :BUNDLED_GEMS, "bundled_gems"
  autoload :CIDetector, "rubygems/ci_detector"
  autoload :DependencyList, "rubygems/dependency_list"
  autoload :Installer, "rubygems/installer"
  autoload :List, "rubygems/util/list"
  autoload :PathSupport, "rubygems/path_support"
  autoload :RequestSet, "rubygems/request_set"
  autoload :Resolver, "rubygems/resolver"
  autoload :Source, "rubygems/source"
  autoload :SourceList, "rubygems/source_list"
  autoload :SpecificationPolicy, "rubygems/specification_policy"
  autoload :Util, "rubygems/util"
end

module Kernel
  private

  def gem(name, *requirements)
    true
  end
end

require "rubygems/version"
