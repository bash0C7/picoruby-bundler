# picoruby-bundler

A Bundler plugin that runs your Ruby scripts and apps, which run on CRuby, on PicoRuby with the same gems.

## Requirements

- CRuby 3.4 or later
- PicoRuby built with this repository's build config

Build PicoRuby as follows, where `<picoruby>` is a checkout of PicoRuby (https://github.com/picoruby/picoruby) and `<picoruby-bundler>` is a checkout of this repository.

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb
```

If OpenSSL is not on the compiler's default search path, add `CFLAGS=-I<openssl>/include LDFLAGS=-L<openssl>/lib`.

Put the resulting `<picoruby>/bin/picoruby` on `PATH`, or set the environment variable `PICORUBY` to its path.

## Installing the plugin

Add this line after the `source` line of your app's `Gemfile`, then run `bundle install` on CRuby.

```ruby
plugin "bundler-picoruby", git: "https://github.com/bash0C7/picoruby-bundler"
```

## Usage

```
bundle picoruby exec <command> [args]
```

`<command>` can be a file path, a gem's command name, or a command name on `PATH`.

If something does not run, `bundle picoruby doctor` tells you whether everything needed to run on PicoRuby is in place.

Gems with C extensions run only when PicoRuby has a replacement for them.

## Examples

| App | What the app needs | Start |
| --- | --- | --- |
| Script | Nothing | `bundle picoruby exec hello.rb` |
| Rack app (Sinatra and others) | `gem "rackup"` in the `Gemfile` | `bundle picoruby exec rackup config.ru` |
| Rails | `config.action_view.erb_implementation = :erubi` in `config/application.rb` | `bundle picoruby exec bin/rails server` |

To create a new Rails app, run `rails new <app> -m <picoruby-bundler>/examples/rails/template.rb`. The app comes with the plugin installed and the setting above, and `bin/rails server` starts the server on PicoRuby.

## Environment variables

| Name | Meaning |
| --- | --- |
| `PICORUBY` | Path of the PicoRuby binary to use. Defaults to `picoruby` on `PATH` |
| `PICORUBY_HEAP_SIZE` | PicoRuby's heap size in KB. Defaults to `131072` |

## License

MIT
