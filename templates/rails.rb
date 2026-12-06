bundler_source =
  if rails_template.match?(%r{\Ahttps?://})
    %(git: "https://github.com/bash0C7/picoruby-bundler")
  else
    %(path: #{File.dirname(File.dirname(rails_template)).inspect})
  end

inject_into_file "Gemfile", "\nplugin \"bundler-picoruby\", #{bundler_source}\n", after: /^source .*\n/

inject_into_file "config/application.rb", "    config.action_view.erb_implementation = :erubi\n", after: /^\s*config\.load_defaults .*\n/

inject_into_file "bin/rails", after: /^APP_PATH = .*\n/ do
  <<~RUBY
    if RUBY_ENGINE == "ruby" && %w[server s].include?(ARGV.first)
      ENV["PICORUBY_HEAP_SIZE"] ||= "131072"
      exec(ENV.fetch("PICORUBY", "picoruby"), "-r", File.expand_path("../.bundle/picoruby/setup.rb", __dir__), __FILE__, *ARGV)
    end
  RUBY
end
