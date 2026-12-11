inject_into_file "Gemfile", "\nplugin \"bundler-picoruby\", git: \"https://github.com/bash0C7/picoruby-bundler\"\ngem \"picoruby-polyfill\", git: \"https://github.com/bash0C7/picoruby-polyfill\"\n", after: /^source .*\n/

inject_into_file "config/application.rb", "    config.action_view.erb_implementation = :erubi\n", after: /^\s*config\.load_defaults .*\n/

inject_into_file "bin/rails", after: /^APP_PATH = .*\n/ do
  <<~RUBY
    if RUBY_ENGINE == "ruby" && %w[server s].include?(ARGV.first)
      ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)
      exec("bundle", "picoruby", "exec", File.expand_path(__FILE__), *ARGV)
    end
  RUBY
end
