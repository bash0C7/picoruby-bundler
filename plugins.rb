require_relative "lib/bundler/picoruby"

Bundler::Plugin::API.hook(Bundler::Plugin::Events::GEM_AFTER_INSTALL_ALL) do |dependencies|
  specs = Bundler.definition.requested_specs
  Bundler::Picoruby.write(
    File.join(Bundler.root.to_s, ".bundle", "picoruby"),
    gem_dirs: Bundler::Picoruby.gem_dirs(specs),
    requires: Bundler::Picoruby.requires(dependencies, specs)
  )
end
