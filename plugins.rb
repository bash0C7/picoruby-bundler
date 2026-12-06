require_relative "lib/bundler/picoruby"

Bundler::Plugin::API.hook(Bundler::Plugin::Events::GEM_AFTER_INSTALL_ALL) do |dependencies|
  Bundler::Picoruby.write(
    File.join(Bundler.root.to_s, ".bundle", "picoruby"),
    gem_dirs: Bundler::Picoruby.gem_dirs(Bundler.definition.requested_specs),
    requires: Bundler::Picoruby.requires(dependencies)
  )
end
