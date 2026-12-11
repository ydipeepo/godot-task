[ドキュメント索引に戻る](index.md)

<a id="cancel-reference"></a>

# Cancel リファレンス

`Cancel` は一方向のキャンセル要求です。保留状態で開始し、一度要求済みになると、保留状態に戻ることはありません。

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

キャンセルのセマンティクスについては、[Concepts](concepts.md#cancellation) を参照してください。

<a id="members"></a>

## メンバー

### Cancel.SKIP

フィルタ付きシグナル引数用のワイルドカード値。

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

キャンセルが要求されたときに正確に一度だけ発行されます。要求がすでに発生している可能性がある場合は、`is_requested()` を優先してください。

**ユースケース**

* キャンセルソースが発火したら、直ちにクリーンアップを実行する。
* UI を更新する（ボタンの有効化/無効化）。
* `Cancel` を別のシステムへブリッジする。

<a id="method-index"></a>

## メソッド一覧

| メソッド | 戻り値 | 典型的な用途 |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | すでに要求済みのソース。 |
| [with_operators](#cancelwith_operators) | `Array` | 手動/外部キャンセル。 |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | 名前付きシグナルが発火したときにキャンセル。 |
| [from_signal](#cancelfrom_signal) | `Cancel` | `Signal` が発火したときにキャンセル。 |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | 一致する発行時にキャンセル。 |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | 同様、フィルタを配列で指定。 |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | `Signal` 用のフィルタ付きバリアント。 |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | 同様、フィルタを配列で指定。 |
| [from](#cancelfrom) | `Cancel` | 動的な INIT 値を正規化。 |
| [from_v](#cancelfrom_v) | `Cancel` | 同様、INIT 配列を指定。 |
| [timeout](#canceltimeout) | `Cancel` | 期限。 |
| [deferred](#canceldeferred) | `Cancel` | 現在のフレームの終了時にキャンセル。 |
| [merged](#cancelmerged) | `Cancel` | キャンセルソースを結合。 |
| [merged_v](#cancelmerged_v) | `Cancel` | 同様、配列を指定。 |
| [is_requested](#cancelis_requested) | `bool` | キャンセル状態を読み取る。 |
| [get_name](#cancelget_name) | `StringName` | デバッグ名。 |

<a id="creation"></a>

## 作成

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

すでに要求済みのキャンセルを作成します。

**ユースケース**

* 即時中止を表現する。
* `Cancel` を返すメソッドをショートサーキットする。
* キャンセル経路をテストする。

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

`[cancel, request: Callable]` を返します。

**ユースケース**

* シグナルでないイベント（メソッド呼び出し、UI アクション）をブリッジする。
* エディタツールから手動でキャンセルを要求できるようにする。
* クラスなしでカスタムキャンセルを構築する。

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

`request` は一度だけ呼び出してください。以降の呼び出しは無視されます。

<a id="signal-sources"></a>

## シグナルソース

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

名前付きシグナルが発火したときにキャンセルを要求します。

**ユースケース**

* ノードがツリーから退出したとき、またはダイアログが閉じたときにタスクをキャンセルする。
* 既存の `completed` シグナル（デフォルト名）を使用する。
* 長時間実行される待機をライフタイムシグナルに結び付ける。

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

`Signal` が発火したときにキャンセルを要求します。

**ユースケース**

* 呼び出し元がすでにシグナルオブジェクトを保持している。
* 汎用 API を介してシグナルを転送する。

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

一致するシグナル発行時にキャンセルを要求します。

**ユースケース**

* 特定の項目が削除されたときだけキャンセルする。
* 無関係な状態変更を無視する。
* id でフィルタし、残りには `Cancel.SKIP` を使用する。

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

フィルタ配列を受け取る非可変長引数バリアント。

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

`Signal` 値を受け取るフィルタ付きバリアント。

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

フィルタ配列を受け取る非可変長引数バリアント。

<a id="normalization"></a>

## 正規化

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

動的な INIT 値をキャンセルに正規化します。[Cancel INIT 表](concepts.md#init-normalization) を参照してください。

**ユースケース**

* 汎用的なキャンセル API を構築する。
* シグナル、オブジェクト、キャンセル、またはタスク記述を受け付ける。
* プラグイン提供のキャンセルソースをサポートする。

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

非可変長引数バリアントです。`from` が受け取る引数配列を渡します：

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## タイミングと合成

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

`timeout_` 秒後にキャンセルを要求します。`0` 以下の値は即時に要求します。

**ユースケース**

* ネットワーク要求や長時間の待機に上限を設ける。
* 再試行の期限を実装する。
* スタックしたカスタムタスクに対するガードを設ける。

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

現在のフレームの終了時にキャンセルを要求します。

**ユースケース**

* 現在のコールバックが終了した後にキャンセルする。
* コンテナの変更中にキャンセルすることを避ける。
* 「1 ターン後にキャンセル」という動作をテストする。

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

いずれかの入力が要求したときに要求します。空の `merged()` はすでに要求済みです。

**ユースケース**

* タイムアウト、UI のキャンセルボタン、ライフタイムシグナルを組み合わせる。
* 複数のシステムから同じタスクを停止できるようにする。
* 画面のキャンセルソースを一元化する。

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"),
	Cancel.from_signal_name(self, &"tree_exiting"))
```

### Cancel.merged_v

```gdscript
static func merged_v(init_array: Array) -> Cancel
```

INIT 値の配列を受け取る非可変長引数バリアント。

<a id="inspection"></a>

## 検査

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

キャンセルが要求されると `true` になります。`false` に戻ることはありません。

**ユースケース**

* クリーンアップがすでに実行されたかどうかを確認する。
* キャンセル後に追加の作業をスケジュールすることを避ける。
* テストで状態をアサートする。

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

`&"Cancel.timeout"` などのデバッグ名を返します。名前は一意ではありません。

**ユースケース**

* ログ出力。
* デバッガのラベル。
* テストのアサーション。
