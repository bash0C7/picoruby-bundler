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
| `test` | CRubyとPicoRuby | 同じcodeをCRubyとPicoRubyで走らせ、結果を比べる |
| `tools/check_no_comments.rb` | CRuby | 渡したRubyのfileにcommentがあれば、その行を出してexit 1で終わる |
| `tools/gen_sha512_constants.rb` | CRuby | `picoruby/lib/digest/sha512_constants.rb`を生成する |

## PicoRubyのbuild

`<picoruby>`はPicoRuby（https://github.com/picoruby/picoruby）のcheckout、`<picoruby-bundler>`はこのrepoのcheckoutのpathです。

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb
```

OpenSSLのheaderとlibraryがcompilerの既定の検索先に無いときは、`CFLAGS`と`LDFLAGS`で渡します。Homebrewでは次のとおりです。

```
rake -C <picoruby> MRUBY_CONFIG=<picoruby-bundler>/picoruby/build_config/host-bundler.rb CFLAGS=-I/opt/homebrew/opt/openssl@3/include LDFLAGS=-L/opt/homebrew/opt/openssl@3/lib
```

binaryは`<picoruby>/bin/picoruby`にできます。`bundle picoruby`、Railsの`bin/rails server`、testは、環境変数`PICORUBY`のpathのbinaryを、無ければ`PATH`の`picoruby`を起動します。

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
- `bin/rails`: CRubyで最初の引数が`server`か`s`のとき、`.bundle/picoruby/setup.rb`を`-r`で渡して、PicoRubyで`bin/rails`を同じ引数のまま`exec`し直す行。環境変数`PICORUBY_HEAP_SIZE`が無ければ`131072`を入れる

### `bundle picoruby`

| command | すること |
| --- | --- |
| `bundle picoruby exec <script> [args]` | `.bundle/picoruby/setup.rb`を`-r`で渡して、PicoRubyで`<script>`を実行する。`<script>`は、fileのpath、bundleのgemのcommand名、`PATH`のcommand名の順に探す。環境変数`PICORUBY_HEAP_SIZE`（KB）が無ければ`131072`を入れる |
| `bundle picoruby shims` | `picoruby/lib`のfileごとに、そのfileが隠すgemか標準libraryのfileを並べる |
| `bundle picoruby doctor` | PicoRubyのbinary、`setup.rb`と`rbconfig.json`があり`Gemfile.lock`より新しいこと、`setup.rb`が積むdirがあることを確かめる |
| `bundle picoruby --help` | 使い方を出す |

## test

```
rake test
```

| task | すること |
| --- | --- |
| `rake test:stdlib` | `test/stdlib`の各testをCRubyとPicoRubyで走らせ、両方がexit 0で終わり、`NG`の行が無く、標準出力が同じで、`<name>_methods.txt`の名前が全部確かめられていることを見る |
| `rake test:frameworks` | `test/frameworks`のminitest、test-unit、rspecのsampleをCRubyとPicoRubyで走らせ、test1件ずつの結果、集計の行、exit statusが同じことを見る |

一部だけ走らせるときは、名前を並べます。

```
ruby test/stdlib/run.rb <name> [<name>...]
ruby test/frameworks/run.rb <framework> [<framework>...]
```

`test/frameworks/run.rb`を直接走らせる前に、`BUNDLE_GEMFILE=test/frameworks/Gemfile bundle install`が要ります。`rake test:frameworks`は、これを先に行います。

### `test/stdlib`のtest

1つのtestは、次のfileでできています。`<name>`を`test/stdlib/run.rb`の`NAMES`に足すと、`rake test:stdlib`が走らせます。

| file | 中身 |
| --- | --- |
| `<name>_test.rb` | `require_relative "check"`のあと、`check(label, expected) { ... }`と`check_raises(label, klass, message)`を並べ、`check_finish`で終える。合えば`ok <label>`、違えば`NG <label>: ...`を出す |
| `<name>_methods.txt` | 確かめるmethodやclassの名前を1行に1つ。CRubyの出力に、labelの最初の語がその名前と同じ`ok`の行が要る |
| `<name>_unsupported.txt` | `<name>_methods.txt`の名前のうち、PicoRubyで揃えられないものを`<名前>: <理由>`で並べる。ここに載る名前は、`ok`の行が無くてよい |

OSや手元の環境で変わる値は、期待値に書かずに出力します。`run.rb`が、CRubyとPicoRubyの出力を1行ずつ比べます。

### `test/frameworks`のsample

`test/frameworks/run.rb`の`FRAMEWORKS`は、道具ごとに、起動するcommand（`command`）、出力からtest1件ずつの結果を取り出すlambda（`results`）、集計の行の正規表現（`summary`）を持ちます。sampleの`minitest_sample.rb`、`test_unit_sample.rb`、`rspec_sample_spec.rb`は、通るtestと落ちるtestを1つずつ持ちます。

`test/frameworks/unsupported.txt`に`<道具>: <理由>`で載る道具は、理由を出して飛ばします。

### Sinatra

`test/sinatra`は、同じSinatraのappを、CRubyとPicoRubyで同じrack handler（`picoruby/lib/rackup/handler/picoruby.rb`）を使って起動し、応答を手で比べるためのappです。`rake test`には入っていません。repoのrootで、次を順に走らせます。2つのserverは別のterminalで起動します。

```
BUNDLE_GEMFILE=test/sinatra/Gemfile bundle install
BUNDLE_GEMFILE=test/sinatra/Gemfile bundle picoruby exec rackup -o 127.0.0.1 -p 9393 test/sinatra/config.ru
BUNDLE_GEMFILE=test/sinatra/Gemfile bundle exec rackup -r ./picoruby/lib/rackup/handler/picoruby.rb -s picoruby -o 127.0.0.1 -p 9394 test/sinatra/config.ru
ruby test/sinatra/sinatra_probe.rb 9393
ruby test/sinatra/sinatra_probe.rb 9394
```

`sinatra_probe.rb`は、`config.ru`の各routeへrequestを送り、応答を出します。2つの出力は、`/`と`/json`の応答にあるRubyの名前と版、`/redirect`の`Location`にあるportだけが違います。

## License

MIT
