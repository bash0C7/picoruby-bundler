require "json"
require "rbconfig"

module Gem
  data = JSON.parse(File.read(File.join(PicorubyBundler::DIR, "rbconfig.json")))["GEM"]
  VERSION = data["VERSION"]
  @path = data["path"]
  @default_dir = data["default_dir"]
  @loaded_specs = {}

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
end

module Kernel
  private

  def gem(name, *requirements)
    true
  end
end

require "rubygems/version"
