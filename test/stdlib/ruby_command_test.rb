require_relative "check"
require "rbconfig"

FIXTURES = File.join(__dir__, "ruby_command_fixtures")
SHOW = File.join(FIXTURES, "show.rb")
FIXTURE_LIB = File.join(FIXTURES, "lib")

def child(*args)
  line = [RbConfig.ruby, *args].map { |arg| "'" + arg.gsub("'", "'\\\\''") + "'" }.join(" ")
  IO.popen(line) { |io| io.read }
end

check("RbConfig.ruby runs the same engine", RUBY_ENGINE) { child("-e", "print RUBY_ENGINE") }
check("RbConfig.ruby runs a script with its arguments", '["show.rb", true, ["a", "b"], false, false]') { child("-W1", SHOW, "a", "b") }
check("RbConfig.ruby with -w", '["show.rb", true, [], true, false]') { child("-w", SHOW) }
check("RbConfig.ruby with -W0", '["show.rb", true, [], nil, false]') { child("-W0", SHOW) }
check("RbConfig.ruby with -I and -r", '["show.rb", true, [], false, true]') { child("-W1", "-I", FIXTURE_LIB, "-r", "ruby_command_fixture_lib", SHOW) }
check("RbConfig.ruby with joined -I and -r", '["show.rb", true, [], false, true]') { child("-W1", "-I#{FIXTURE_LIB}", "-rruby_command_fixture_lib", SHOW) }
check("RbConfig.ruby with -I of two directories", "[true, true]") do
  child("-I", "#{FIXTURES}:#{FIXTURE_LIB}", "-e", "print [$LOAD_PATH[0] == #{FIXTURES.inspect}, $LOAD_PATH[1] == #{FIXTURE_LIB.inspect}].inspect")
end
check("RbConfig.ruby stops reading options at --", '["show.rb", true, ["-x"], false, false]') { child("-W1", "--", SHOW, "-x") }
check("RbConfig.ruby with a script relative to the current directory", '["show.rb", true, [], false, false]') do
  Dir.chdir(FIXTURES) { child("-W1", "show.rb") }
end
check("RbConfig.ruby runs the relative script in the current directory, not in -I", "cwd") do
  Dir.chdir(FIXTURES) { child("-I", "lib", "shadow.rb") }
end
check("RbConfig.ruby runs the script as the main program", '[1, 2, "frames.rb", "frames.rb"]') do
  Dir.chdir(FIXTURES) { child("frames.rb") }
end
check("RbConfig.ruby with -e sets $0", '"-e"') { child("-e", "print $0.inspect") }
check("RbConfig.ruby with -e and arguments", '["a"]') { child("-e", "print ARGV.inspect", "a") }
check("RbConfig.ruby with -e and arguments after --", '["-x"]') { child("-e", "print ARGV.inspect", "--", "-x") }
check("RbConfig.ruby passes no option through the environment", "[]") do
  child("-I", FIXTURE_LIB, "-rruby_command_fixture_lib", "-w", "-e", "print ENV.keys.grep(/\\APICORUBY_RUBY_/).inspect")
end

check_finish
