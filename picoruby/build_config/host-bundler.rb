load File.join(MRUBY_ROOT, "build_config", "host-full.rb")

MRuby.targets["host"].instance_eval do
  gems.delete "picoruby-logger"
  gems.delete "picoruby-net-http"
end
