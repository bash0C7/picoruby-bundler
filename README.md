# picoruby-bundler

PicoRubyで、CRubyのBundlerが解決したpure Rubyのgemを読み込むための部品です。

CRubyで`bundle install`すると、Bundler plugin `bundler-picoruby`が`.bundle/picoruby/setup.rb`を書き出します。PicoRubyは`picoruby -r .bundle/picoruby/setup.rb`でこのfileを読み、Bundlerと同じload pathでscriptを実行します。

## 構成

| 部品 | 動く場所 | 役割 |
| --- | --- | --- |
| `plugins.rb`、`lib/bundler/picoruby.rb` | CRuby | `bundle install`のたびに`.bundle/picoruby/setup.rb`と`rbconfig.json`を書き出す。`bundle picoruby`のsubcommandを持つ |
| `picoruby/lib` | PicoRuby | CRubyの標準libraryとC拡張の代わり（file名はCRubyのfeature名と同じ）、CRubyとの互換のmethod（`picoruby_compat`）、`bundler/setup`、`rackup/handler/picoruby`を置く |
| `picoruby/build_config/host-bundler.rb` | PicoRubyのbuild | PicoRubyの`build_config/host-full.rb`を読み、`picoruby-logger`と`picoruby-net-http`を外す |
| `templates/rails.rb` | CRuby | `rails new`のapp templateとして、生成するappをPicoRubyで起動する設定を書く |

## PicoRubyのbuild

`<picoruby>`はPicoRuby（https://github.com/picoruby/picoruby）のcheckout、`<picoruby-bundler>`はこのrepoのcheckoutのpathです。

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb
```

OpenSSLのheaderとlibraryがcompilerの既定の検索先に無いときは、`CFLAGS`と`LDFLAGS`で渡します。Homebrewでは次のとおりです。

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb CFLAGS=-I/opt/homebrew/opt/openssl@3/include LDFLAGS=-L/opt/homebrew/opt/openssl@3/lib
```

binaryは`<picoruby>/bin/picoruby`にできます。`PATH`に置くか、環境変数`PICORUBY`にpathを入れます。

## 使い方

### gemを読むscript

1. `Gemfile`の`source`の行の後に、pluginの行を足します。

   ```ruby
   plugin "bundler-picoruby", path: "<picoruby-bundler>"
   ```

2. CRubyで`bundle install`します。`.bundle/picoruby/setup.rb`と`.bundle/picoruby/rbconfig.json`ができます。
3. PicoRubyで実行します。

   ```
   picoruby -r .bundle/picoruby/setup.rb <script>
   ```

`Bundler.require`は、C拡張を持つgemを、PicoRubyの組み込みgemか`picoruby/lib`に代わりがあるときだけ`require`します。

### Rails

```
rails new <app> -m <picoruby-bundler>/templates/rails.rb
cd <app>
bin/rails server
```

`rails new`から`bin/rails generate`、`bin/rails db:migrate`まではCRubyで動きます。`bin/rails server`だけが、PicoRubyのprocessで動きます。

templateは、生成するappの次の3か所を書きます。

- `Gemfile`: pluginの行
- `config/application.rb`: `config.action_view.erb_implementation = :erubi`
- `bin/rails`: CRubyで`server`か`s`を受けたら、`picoruby -r .bundle/picoruby/setup.rb bin/rails server`へ`exec`する行

`bin/rails server`が起動するbinaryは、環境変数`PICORUBY`のpath、無ければ`PATH`の`picoruby`です。環境変数`PICORUBY_HEAP_SIZE`が無ければ`131072`を入れます。

### `bundle picoruby`

| command | すること |
| --- | --- |
| `bundle picoruby exec <script> [args]` | `.bundle/picoruby/setup.rb`を`-r`で渡して、PicoRubyで`<script>`を実行する。`<script>`は`bin/rails`のようなfileのpath、bundleのgemのcommand名、`PATH`のcommand名のどれでもよい |
| `bundle picoruby shims` | `picoruby/lib`のfileごとに、そのfileが隠すgemか標準libraryのfileを並べる |
| `bundle picoruby doctor` | PicoRubyのbinary、`setup.rb`と`rbconfig.json`があり`Gemfile.lock`より新しいこと、`setup.rb`が積むdirがあることを確かめる |
| `bundle picoruby --help` | 使い方を出す |

## test

```
rake test
```

環境変数`PICORUBY`で、testするPicoRubyのbinaryを選びます。

| task | すること |
| --- | --- |
| `rake test:stdlib` | `test/stdlib`の各testをCRubyとPicoRubyで走らせ、出力が同じことを確かめる |
| `rake test:frameworks` | `test/frameworks`のminitest、test-unit、rspecのsampleをCRubyとPicoRubyで走らせ、test1件ずつの結果、集計の行、exit statusが同じことを確かめる。`test/frameworks/unsupported.txt`に載る道具は理由を出して飛ばす |

## License

MIT
