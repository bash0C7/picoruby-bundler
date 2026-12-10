task test: ["test:stdlib", "test:frameworks", "test:sinatra"]

namespace :test do
  task :stdlib do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/stdlib/bundler_require_fixtures/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/stdlib/run.rb")
  end

  task :frameworks do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/frameworks/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/frameworks/run.rb")
  end

  task :sinatra do
    sh({ "BUNDLE_GEMFILE" => File.join(__dir__, "test/sinatra/Gemfile") }, "bundle", "install", "--quiet")
    ruby File.join(__dir__, "test/sinatra/run.rb")
  end
end
