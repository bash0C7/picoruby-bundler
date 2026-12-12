load File.join(MRUBY_ROOT, "build_config", "host-full.rb")

MRuby.targets["host"].instance_eval do
  cc.defines << "MRB_USE_REFINEMENTS"
  cc.defines << "MRB_USE_ALL_SYMBOLS"
  gems.delete "picoruby-logger"
  gems.delete "picoruby-net-http"
  gems.delete "picoruby-drb"
  gems.delete "picoruby-regexp"
  gem gemdir: "#{MRUBY_ROOT}/mrbgems/picoruby-mruby/lib/mruby/mrbgems/mruby-regexp"
  gems.delete "picoruby-net-ntp"
  gems.delete "picoruby-net-websocket"
  gems.delete "picoruby-net-mqtt"
  gem core: "picoruby-mbedtls"
  gem gemdir: "#{MRUBY_ROOT}/mrbgems/picoruby-mruby/lib/mruby/mrbgems/mruby-socket"
  gems["mruby-compiler"].build_config_initializer = proc do
    cc.defines.delete "PRISM_BUILD_MINIMAL"
    cc.defines << "PRISM_EXCLUDE_JSON"
    cc.defines << "PRISM_EXCLUDE_PRETTYPRINT"
    cc.defines << "PRISM_ENCODING_EXCLUDE_FULL"
  end
  gem gemdir: File.expand_path("../../mrbgems/picoruby-prism-native", __dir__)
  gem gemdir: File.expand_path("../../mrbgems/picoruby-posix-native", __dir__)
end
