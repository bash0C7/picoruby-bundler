# picoruby-bundler

CRubyのBundlerで入れたpure Rubyのgemを、PicoRubyで動かすためのBundler pluginです。

## 用意

CRuby 3.4以上が要ります。

PicoRubyを、このrepoのbuild configでbuildします。`<picoruby>`はPicoRuby（https://github.com/picoruby/picoruby）のcheckout、`<picoruby-bundler>`はこのrepoのcheckoutのpathです。

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb
```

OpenSSLがcompilerの既定の検索先に無いときは、`CFLAGS=-I<openssl>/include LDFLAGS=-L<openssl>/lib`を足します。

できた`<picoruby>/bin/picoruby`を`PATH`に置くか、環境変数`PICORUBY`にpathを入れます。

## 使い方

### script

1. `Gemfile`の`source`の行の後に、pluginの行を足します。

   ```ruby
   plugin "bundler-picoruby", path: "<picoruby-bundler>"
   ```

2. CRubyで`bundle install`します。
3. PicoRubyで実行します。

   ```
   bundle picoruby exec <script> [args]
   ```

C拡張を持つgemは、PicoRubyに代わりがあるときだけ動きます。

### Rails

```
rails new <app> -m <picoruby-bundler>/templates/rails.rb
cd <app>
bin/rails server
```

`bin/rails server`だけがPicoRubyで動き、それ以外の`bin/rails`のcommandはCRubyで動きます。

## command

| command | すること |
| --- | --- |
| `bundle picoruby exec <script> [args]` | PicoRubyで`<script>`を実行する。`<script>`は、fileのpath、gemのcommand名、`PATH`のcommand名のどれでもよい |
| `bundle picoruby doctor` | PicoRubyのbinaryと、`bundle install`が作るfileが揃っているかを確かめる |

## 環境変数

| 名前 | 意味 |
| --- | --- |
| `PICORUBY` | 使うPicoRubyのbinaryのpath。無ければ`PATH`の`picoruby` |
| `PICORUBY_HEAP_SIZE` | PicoRubyのheapの大きさ（KB）。無ければ`131072` |

## License

MIT
