---
name: run-gem-on-picoruby
description: picoruby-bundlerで、あるgem、framework、test runner、appをPicoRubyで動かし、CRubyとの差を全部洗い出すときに使う。「XをPicoRubyで動かしたい」「rspec/minitest/test-unitを通したい」「Sinatra/RailsがPicoRubyで落ちる」などの依頼。穴を1つずつ剥がして全部並べ、それぞれをclose-gapかfile-gap-issueに渡し、結果を比べるtestを置くまでの手順。
---

# gemをPicoRubyで動かし、差を洗い出す

目標は、そのgemがCRubyと同じ結果を出すまでに埋める差を、全部並べること。1つ目の穴で止まらず、最後まで剥がす。

## 0. 用意

- PicoRubyを、READMEの「PicoRubyのbuild」の手順でbuildしておく。`<binary>`はそのbinaryのpath。
- gemを入れた`Gemfile`を置くdirを`<dir>`とする。`Gemfile`には、READMEの「gemを読むscript」のpluginの行を足す。
- `BUNDLE_GEMFILE=<dir>/Gemfile bundle install`で、`<dir>/.bundle/picoruby/setup.rb`を作る。

## 1. CRubyと並べて走らせる

同じcommandを、`<dir>`をcwdにして、CRubyとPicoRubyで走らせる。

```
BUNDLE_GEMFILE=<dir>/Gemfile bundle exec <command> [args]
PICORUBY=<binary> BUNDLE_GEMFILE=<dir>/Gemfile bundle picoruby exec <command> [args]
```

比べる処理は`tmp/`のRuby scriptに書き、`Open3.capture2e(env, *command, chdir: dir)`で両方を起動して、出力とexit statusを並べる。

## 2. 穴を1つずつ剥がす

PicoRubyで止まったら、CLAUDE.mdの「差の調べ方」で原因の行を特定する。次の穴へ進むため、その穴だけを避ける仮置きをwrapperに書き、もう一度走らせる。CRubyと同じ結果になるまで繰り返す。

- wrapperは`tmp/<topic>/<command>`に置き、元のcommandと同じfile名にする。gemは`$0`のfile名で分岐することがある（rspecは`$0`が`rspec`でないとDRbの経路に入る）。
- wrapperは、仮置きを書いたあと、元のcommandがすることをする（rspecなら`require "rspec/core"`と`RSpec::Core::Runner.invoke`）。
- `bundle picoruby exec`には、wrapperのpathを`<command>`の代わりに渡す。fileのpathは、gemのcommand名より先に探される。

例（rspec）：

| 剥がした順 | 穴 | wrapperの仮置き |
| --- | --- | --- |
| 1 | `rescue`がmoduleの`===`を呼ばない | rspec-supportの定数を`Exception`に差し替え |
| 2 | `SecurityError`が無い | classを定義 |
| 3 | `ripper`が無い | `Ripper.sexp`がnilを返すstubを`$LOAD_PATH`の先頭に置く |

## 3. 穴を分ける

| 穴 | 行き先 |
| --- | --- |
| picoruby-bundlerの中で、CRubyと同じ振る舞いにできる | close-gapのskill |
| PicoRuby本体かmrubyの変更、または新しい部品が要る | file-gap-issueのskill |

## 4. 結果を比べるtestを置く

- test runnerなら、`test/frameworks`にsample（通るtestと落ちるtestを1つずつ）を置き、READMEの「`test/frameworks`のsample」のとおり`FRAMEWORKS`に足す。issueに回した穴が残るときは、`test/frameworks/unsupported.txt`に理由とissue番号を書く。
- libraryなら、使うmethodごとに`test/stdlib`のtestを書く。揃えられないmethodは、`<name>_unsupported.txt`に理由とissue番号を書く。
- serverとして動くappは、`test/sinatra`のように、同じrequestを両方へ送って応答を並べるscriptを置く。serverは、`lsof -nP -iTCP:<port> -sTCP:LISTEN`でPIDを確かめて止める。
