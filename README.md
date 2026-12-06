# picoruby-bundler

CRubyのBundlerで入れたpure Rubyのgemを、PicoRubyで動かすためのBundler plugin（gem名は`bundler-picoruby`）です。

CRubyで`bundle install`すると、pluginが`.bundle/picoruby/setup.rb`を書き出します。`bundle picoruby exec`は、この`setup.rb`を読んだPicoRubyで、scriptやcommandを動かします。PicoRubyに無い標準libraryやC拡張の代わりはpluginの中にあり、`setup.rb`が読み込みます。

## 用意

- CRuby 3.4以上
- このrepoのbuild configでbuildしたPicoRuby

PicoRubyは次のようにbuildします。`<picoruby>`はPicoRuby（https://github.com/picoruby/picoruby）のcheckout、`<picoruby-bundler>`はこのrepoのcheckoutのpathです。

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb
```

OpenSSLがcompilerの既定の検索先に無いときは、`CFLAGS=-I<openssl>/include LDFLAGS=-L<openssl>/lib`を足します。

できた`<picoruby>/bin/picoruby`を`PATH`に置くか、環境変数`PICORUBY`にpathを入れます。

## pluginの入れ方

appの`Gemfile`の`source`の行の後に、次の行を足して、CRubyで`bundle install`します。

```ruby
plugin "bundler-picoruby", git: "https://github.com/bash0C7/picoruby-bundler"
```

## 使い方

```
bundle picoruby exec <command> [args]
```

`<command>`は、fileのpath、gemのcommand名、`PATH`のcommand名のどれでもよいです。

動かないときは、`bundle picoruby doctor`でPicoRubyのbinaryと`setup.rb`が揃っているかを確かめます。

C拡張を持つgemは、PicoRubyに代わりがあるときだけ動きます。

## 例

| app | appに要るもの | 起動 |
| --- | --- | --- |
| script | 無し | `bundle picoruby exec hello.rb` |
| Rackのapp（Sinatraなど） | `Gemfile`の`gem "rackup"` | `bundle picoruby exec rackup config.ru` |
| Rails | `config/application.rb`の`config.action_view.erb_implementation = :erubi` | `bundle picoruby exec bin/rails server` |

Railsのappを新しく作るときは、`rails new <app> -m <picoruby-bundler>/examples/rails/template.rb`で、pluginの行と`erubi`の設定が入り、`bin/rails server`だけでPicoRubyのserverが起動するようになります。

## 環境変数

| 名前 | 意味 |
| --- | --- |
| `PICORUBY` | 使うPicoRubyのbinaryのpath。無ければ`PATH`の`picoruby` |
| `PICORUBY_HEAP_SIZE` | PicoRubyのheapの大きさ（KB）。無ければ`131072` |

## License

MIT
