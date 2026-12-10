includes = ENV.delete("PICORUBY_RUBY_INCLUDES").to_s.split(":").reject(&:empty?)
features = ENV.delete("PICORUBY_RUBY_FEATURES").to_s.split(":").reject(&:empty?)
verbose = ENV.delete("PICORUBY_RUBY_VERBOSE").to_s
$VERBOSE = { "true" => true, "false" => false, "nil" => nil }.fetch(verbose) unless verbose.empty?

$LOAD_PATH.unshift(*includes.map { |dir| File.expand_path(dir) })
features.each { |feature| require feature }

if $0 != "-e" && !File.file?($0)
  warn "ruby: No such file or directory -- #{$0} (LoadError)"
  exit 1
end
