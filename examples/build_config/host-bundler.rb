load File.join(MRUBY_ROOT, "build_config", "host-full.rb")

MRuby.targets["host"].instance_eval do
  cc.defines << "MRB_USE_REFINEMENTS"
  cc.defines << "MRB_USE_ALL_SYMBOLS"
  gems.delete "picoruby-logger"
  gems.delete "picoruby-net-http"
  gems.delete "picoruby-drb"
end
