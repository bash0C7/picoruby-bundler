task test: ["test:stdlib", "test:frameworks"]

namespace :test do
  task :stdlib do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/stdlib/bundler_require_fixtures/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/stdlib/run.rb")
  end

  task :frameworks do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/frameworks/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/frameworks/run.rb")
  end
end
