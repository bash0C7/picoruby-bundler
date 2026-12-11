require "bundler"
require_relative "lib/bundler/picoruby"

PICORUBY_SOURCE = File.join(__dir__, "tmp/picoruby")

task :picoruby do
  Bundler::Picoruby.build(PICORUBY_SOURCE) or abort("picoruby: build of PicoRuby #{Bundler::Picoruby::PICORUBY_REVISION} failed")
end

task :picoruby_binary do
  next if ENV["PICORUBY"]
  Rake::Task[:picoruby].invoke
  ENV["PICORUBY"] = Bundler::Picoruby.built_binary(PICORUBY_SOURCE)
end

task test: ["test:stdlib", "test:frameworks", "test:sinatra"]

namespace :test do
  task stdlib: :picoruby_binary do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/stdlib/bundler_require_fixtures/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/stdlib/run.rb")
  end

  task frameworks: :picoruby_binary do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/frameworks/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/frameworks/run.rb")
  end

  task sinatra: :picoruby_binary do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/sinatra/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/sinatra/run.rb")
  end
end
