# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task は、擬似非同期プログラミングのための GDScript アドオンです。シグナル、コルーチン、タイマー、リソース読み込み、HTTP リクエストを await 可能な `Task` 値に変換し、`Cancel` による協調的キャンセルを提供します。

```gdscript
# シグナルを待機し、その引数を取得します。
var args: Variant = await Task.from_signal_name(self, &"completed").wait()

# 並列に実行し、入力順で結果を収集します。
var results: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_method_name(self, &"load_data"),
	Task.http_get("https://example.com/data.json"),
])
```

**Godot 4.8** 以降が必要です。

## インストール

1. `addons/godot-task` をプロジェクトの `addons/` ディレクトリにコピーします。
2. **プロジェクト > プロジェクト設定 > プラグイン** で **Godot Task** を有効にします。
3. プラグインは `_TaskAutoload` シングルトンを自動的に登録します。

## ドキュメント

| ドキュメント | 内容 |
| --- | --- |
| [ドキュメント一覧](docs/ja/index.md) | 概要とドキュメントマップ |
| [概念](docs/ja/concepts.md) | Task の状態、キャンセル、INIT の正規化、監視 |
| [Task リファレンス](docs/ja/reference-task.md) | すべての `Task` メソッド、シグネチャ、動作、ユースケース |
| [Cancel リファレンス](docs/ja/reference-cancel.md) | すべての `Cancel` メソッドとユースケース |
| [カスタムタスクとキャンセル](docs/ja/reference-custom.md) | `CustomTask`、`CustomCancel`、監視版 |
| [レシピ](docs/ja/recipes.md) | よくある状況向けのコピー可能なパターン |

## 概要

```gdscript
# 完了 / キャンセル / 永久に未決定。
var a := Task.completed(123)
var b := Task.canceled()
var c := Task.never()

# メソッド、シグナル、動的な値をラップします。
var d := Task.from_method_name(self, &"do_work")
var e := Task.from_signal_name(self, &"finished")
var f := Task.from(self, &"do_work", [1, 2])

# 組み合わせます。
var all := Task.all(a, d, 7)
var first := Task.any(d, e)
var settled := Task.all_settled(a, b)

# 待機をキャンセルします。
var result: Variant = await Task.delay(10.0).wait(Cancel.timeout(1.0))
```

## ライセンス

このプロジェクトのすべての内容は、添付の 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) ライセンスで提供されます。

### 帰属

帰属は必須ではありませんが、歓迎します。クレジットを記載する場合は "Ydi" としてください。
