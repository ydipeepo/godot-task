[ドキュメント索引に戻る](index.md)

<a id="custom-tasks-and-cancels"></a>

# カスタムタスクとキャンセル

組み込みファクトリはほとんどのケースをカバーします。外部イベントやリソースに独自の型が必要な場合は、これらのクラスから派生させてください。

| 基底クラス | 使用する場合 |
| --- | --- |
| `CustomTask` | 独自の `Task` 実装が必要な場合。 |
| `CustomCancel` | 独自のキャンセルソースが必要な場合。 |
| `MonitoredCustomTask` | カスタムタスクがデッドロックする可能性があり、検出する必要がある場合。 |
| `MonitoredCustomCancel` | カスタムキャンセルがスタックする可能性があり、検出する必要がある場合。 |

## CustomTask

```mermaid
flowchart LR
    Pending["STATE_PENDING"] -->|"wait()"| Waiting["STATE_PENDING_WITH_WAITERS"]
    Pending -->|"release_complete(result)"| Completed["STATE_COMPLETED"]
    Waiting -->|"release_complete(result)"| Completed
    Pending -->|"release_cancel()"| Canceled["STATE_CANCELED"]
    Waiting -->|"release_cancel()"| Canceled
    Completed -->|"finalize() once"| Done["settled"]
    Canceled -->|"finalize() once"| Done
```

`CustomTask` は `Task` の状態管理を実装します。提供するものは次のとおりです。

* コンストラクタに渡すデバッグ名。
* `release_complete(result)` または `release_cancel()` を呼び出すイベント。
* `finalize()` によるクリーンアップ。

```gdscript
class MyTask extends CustomTask:

	func _init() -> void:
		super(&"MyTask")
		release_complete.call_deferred(123)

	func finalize() -> void:
		pass
```

```gdscript
var value: Variant = await MyTask.new().wait()
```

<a id="rules"></a>

### ルール

* `release_complete` または `release_cancel` を**正確に 1 回**呼び出します。
* `finalize()` はタスクの確定後に正確に 1 回だけ呼び出されます。自分で呼び出さないでください。
* `finalize()` でシグナルを切断し、リソースを解放します。
* `CustomTask` は保留状態で開始します。`release_complete` / `release_cancel` を呼び出すまで完了しません。
* 別の `CustomTask` を await する場合は、`temporary_wait` / `temporary_release` を使用します。
* 通常の `Task` を await する場合は、キャンセルとして `get_cascade_cancel()` を渡します。

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

`super(name)` に渡した名前を返します。`Task.get_name` を実装します。

**用途:** ログ、デバッガーのラベル、テストのアサーション。

### CustomTask.get_state

```gdscript
func get_state() -> int
```

`CustomTask` が維持する状態を返します。

**用途:** 正確な状態を必要とする診断やログ出力。

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

このタスクが完了またはキャンセルによって確定したときに要求される共有キャンセルを返します。
タスクがすでに確定している場合、返されるキャンセルはすでに要求済みです。

**用途**

* 親タスクが確定したときに子を停止させるため、子の `Task.wait(cancel)` に渡します。
* コンビネータやカスタムタスクで孤立した待機を防ぎます。
* 親の結果だけがまだ必要なときにバックグラウンド処理を停止します。

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

返されたキャンセルを手動で要求しないでください。

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

`release_complete` または `release_cancel` が呼ばれるまで待機します。キャンセル要求は `release_cancel` を介してこのタスクをキャンセルします。

**用途:** 呼び出し側は組み込みタスクとまったく同じようにカスタムタスクを await できます。

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

結果を保存し、完了状態へ遷移して、待機者を起こします。

**用途**

* 外部操作が成功したときに完了する。
* 手動パイプラインの最終値を公開する。
* カスタムイベントブリッジから値を返す。

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

キャンセル済み状態へ遷移して待機者を起こします。`wait()` は `null` を返します。

**用途**

* 外部操作を失敗させる。
* 必要なオブジェクトが消えたときに中止する。
* カスタムタイムアウトまたは検証失敗を実装する。

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

呼び出し元のキャンセルを登録せずに、別の `CustomTask` を待機します。`object` として `self` を渡します。

**用途**

* 内側のタスクの待機者に影響を与えずにカスタムタスクを組み合わせる。
* 複数のカスタムタスクから共有タスクを待機する。
* `temporary_release` で特定の待機者を解放する。

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

すべての呼び出しは、通常は `finalize()` 内で、`temporary_release` とペアにする必要があります。

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

`temporary_wait(object)` で作成された待機を解放します。`temporary_wait` より前に発生した解放は記憶されるため、待機はすぐに戻ります。

**用途**

* 内側のタスクをキャンセルせずに依存関係をキャンセルする。
* `finalize()` でクリーンアップする。
* 依存している側が破棄されている間でも、タスクを確定できるようにする。

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

タスクが確定したときに正確に 1 回だけ呼ばれるクリーンアップフックです。

**用途**

* シグナルを切断する。
* ワーカーノード/タイマーを解放する。
* `temporary_wait` の参照を解放する。

直接呼び出さないでください。

<a id="complete-example-signal-backed-custom-task"></a>

### 完全な例: シグナルベースのカスタムタスク

```gdscript
class SignalTask extends CustomTask:

	var _object: Object
	var _signal_name: StringName

	func _init(object: Object, signal_name: StringName) -> void:
		super(&"SignalTask")
		_object = object
		_signal_name = signal_name
		_object.connect(_signal_name, _on_signal)

	func _on_signal(...args: Array) -> void:
		release_complete(args)

	func finalize() -> void:
		if is_instance_valid(_object) and _object.is_connected(_signal_name, _on_signal):
			_object.disconnect(_signal_name, _on_signal)
		_object = null
```

<a id="complete-example-composing-custom-tasks"></a>

### 完全な例: カスタムタスクの組み合わせ

```gdscript
class ChainTask extends CustomTask:

	var _dependency: CustomTask

	func _init(dependency: CustomTask) -> void:
		super(&"ChainTask")
		_dependency = dependency
		_fork()

	func _fork() -> void:
		var result: Variant = await _dependency.temporary_wait(self)
		if not is_pending():
			return
		if _dependency.is_completed():
			release_complete(result)
		else:
			release_cancel()

	func finalize() -> void:
		_dependency.temporary_release(self)
		_dependency = null
```

## CustomCancel

```mermaid
flowchart LR
    Pending["pending"] -->|"request()"| Requested["requested"]
    Requested -->|"finalize() once"| Done["settled"]
```

`CustomCancel` は `Cancel` の状態管理を実装します。提供するものは次のとおりです。

* コンストラクタに渡すデバッグ名。
* `request()` を呼び出すイベント。
* `finalize()` によるクリーンアップ。

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### ルール

* イベントが発生したときに `request()` を呼び出します。以降の呼び出しは無視されます。
* `requested` は 1 回だけ発行されます。
* `finalize()` は要求後に正確に 1 回だけ呼び出されます。自分で呼び出さないでください。
* `finalize()` でシグナルを切断し、リソースを解放します。

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

キャンセルが要求されたかどうかを返します。

**用途:** キャンセル後に新しい処理を開始しない、テストで状態をアサートする、クリーンアップをガードする。

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

`super(name)` に渡した名前を返します。

**用途:** ログ、デバッガーのラベル、テストのアサーション。

### CustomCancel.request

```gdscript
func request() -> void
```

キャンセルを要求し、`requested` を発行し、`finalize()` を 1 回呼び出します。

**用途**

* ボタンまたは入力アクションがキャンセルを要求する。
* ライフタイムオブジェクトが解放される。
* カスタムプロトコルが中止メッセージを受信する。

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

要求後に正確に 1 回だけ呼ばれるクリーンアップフックです。

**用途**

* ソースシグナルを切断する。
* タイマーまたはワーカーを解放する。
* 参照をクリアする。

直接呼び出さないでください。

<a id="complete-example-custom-cancel-from-a-method"></a>

### 完全な例: メソッドからのカスタムキャンセル

```gdscript
class MethodCancel extends CustomCancel:

	var _callback: Callable

	func _init(callback: Callable) -> void:
		super(&"MethodCancel")
		_callback = callback

	func request() -> void:
		_callback.call()
		super.request()

	func finalize() -> void:
		_callback = Callable()
```

## MonitoredCustomTask

`MonitoredCustomTask` は、アドオンのモニターにデッドロックを報告する `CustomTask` です。バグによってタスクが永久に保留状態になる可能性がある場合に使用します。

```gdscript
class GuardedTask extends MonitoredCustomTask:

	func _init(source: Object) -> void:
		super(&"GuardedTask")
		_source = source

	func is_indefinitely_pending() -> bool:
		return not is_instance_valid(_source)

	func finalize() -> void:
		_source = null

	var _source: Object
```

### MonitoredCustomTask.is_indefinitely_pending

```gdscript
func is_indefinitely_pending() -> bool
```

タスクが保留状態の間、定期的に呼び出されます。将来のイベントでも確定できなくなった場合にのみ `true` を返します。モニターは、`is_indefinitely_pending()` が `godot_task/monitor/confirm_frames` 回連続のチェックで `true` を返した後（デフォルトは `2`）、`release_cancel()` を呼び出します。

**用途**

* 解放済みのシグナル所有者を検出する。
* 失われたワーカー/接続を検出する。
* ステートマシン内の不可能な状態を検出する。

通常のタイムアウト処理として使用しないでください。その用途には `Cancel.timeout` を使用します。

## MonitoredCustomCancel

`MonitoredCustomCancel` は、デッドロックを報告する `CustomCancel` です。キャンセルソースが今後発火できなくなったときに、`is_indefinitely_pending()` から `true` を返します。モニターは、設定された回数だけ連続で `true` が返された後（`godot_task/monitor/confirm_frames`、デフォルトは `2`）、`request()` を呼び出します。

```gdscript
class GuardedCancel extends MonitoredCustomCancel:

	func _init(source: Object) -> void:
		super(&"GuardedCancel")
		_source = source

	func is_indefinitely_pending() -> bool:
		return not is_instance_valid(_source)

	func finalize() -> void:
		_source = null

	var _source: Object
```

<a id="checklist-for-custom-implementations"></a>

## カスタム実装のチェックリスト

1. `_init` で `super(name)` を呼び出す。
2. 完了またはキャンセルを正確に 1 回だけ行う。
3. `finalize()` を実装する。
4. 接続したシグナルを切断する。
5. 通常の `Task` の子には `get_cascade_cancel()` を使用する。
6. `CustomTask` の子には `temporary_wait` / `temporary_release` を使用する。
7. 永久に待機する可能性がある場合は監視付きのバリアントから派生させ、連続チェックで `is_indefinitely_pending()` が `true` を返し続けるようにする。
8. 完了、キャンセル、クリーンアップの各経路のテストを追加する。
