require_relative "lib/bundler/picoruby"

Bundler::Plugin::API.hook(Bundler::Plugin::Events::GEM_AFTER_INSTALL_ALL) do |dependencies|
  specs = Bundler.definition.requested_specs
  Bundler::Picoruby.write(
    Bundler::Picoruby.dir,
    gem_dirs: Bundler::Picoruby.gem_dirs(specs),
    requires: Bundler::Picoruby.requires(dependencies, specs)
  )
end

class PicorubyCommand < Bundler::Plugin::API
  command "picoruby"

  def exec(_command, args)
    Bundler::Picoruby.run(args)
  end
end
