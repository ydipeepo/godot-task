[ドキュメント索引に戻る](index.md)

<a id="recipes"></a>

# レシピ

よくある状況向けの具体的なパターン集です。シグネチャと完全な動作については、
[Task リファレンス](reference-task.md) と [Cancel リファレンス](reference-cancel.md) を参照してください。

<a id="wrap-a-method-or-coroutine"></a>

## メソッドまたはコルーチンをラップする

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

メソッドが引数を取らない場合は、`Task.from_method_name(self, &"load_level")` を使用します。

<a id="wrap-a-one-shot-signal"></a>

## 単発シグナルをラップする

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

結果はシグナル引数の配列です。タイムアウトと完了したシグナルを区別する必要がある場合は、タスクの状態を確認します。

<a id="wait-for-a-specific-signal-argument"></a>

## 特定のシグナル引数を待つ

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## メソッドにキャンセルを提供する

メソッドは追加で `Callable` 引数を 1 つ受け取ることができます。タスクをキャンセルするには、それを呼び出します。

```gdscript
var ready := false

func wait_until_ready(cancel: Callable) -> bool:
	while not ready:
		if cancel.is_valid():
			cancel.call()
			return false
		await get_tree().process_frame
	return true

var succeeded: Variant = await Task
	.from_method_name(self, &"wait_until_ready")
	.wait(Cancel.timeout(10.0))
```

<a id="run-independent-work-in-parallel"></a>

## 独立した処理を並列で実行する

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` はフェイルファストです。いずれかの入力がキャンセルされると、集約タスクもキャンセルされます。すべての項目を試行する必要がある場合は `all_settled` を使用します。

<a id="run-everything-and-inspect-each-outcome"></a>

## すべてを実行して各結果を検査する

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([
	Task.from_method_name(self, &"validate_a"),
	Task.from_method_name(self, &"validate_b"),
	Task.from_method_name(self, &"validate_c"),
])

for task: Task in tasks:
	if task.is_canceled():
		print("validation failed")
```

<a id="use-the-fastest-successful-result"></a>

## 最速の成功結果を使用する

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` は、すべての入力がキャンセルされるまで、キャンセルされた入力を無視します。

<a id="detect-the-first-settled-operation"></a>

## 最初に決着した操作を検出する

失敗も結果として扱う場合は `race` を使用します。勝者は `Task` として返されます。

```gdscript
var winner: Variant = await Task.wait_race_v([
	Task.from_method_name(self, &"connect_primary"),
	Task.from_method_name(self, &"connect_backup"),
])

if winner.is_completed():
	print("connected")
else:
	print("the first attempt failed")
```

<a id="add-a-timeout-to-any-wait"></a>

## 任意の待機にタイムアウトを追加する

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

タスク自体がキャンセルされたことを知る必要がある場合は、`Task.any(task, Task.delay(t))` よりもこの方法を推奨します。

<a id="cancel-a-whole-chain"></a>

## チェーン全体をキャンセルする

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"))

var task := Task
	.from_method_name(self, &"request_data")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")

var result: Variant = await task.wait(cancel)
```

キャンセルが要求されると、集約タスクがキャンセルされ、カスケードによって保留中の子の待機が停止します。

<a id="sequence-ui-steps"></a>

## UI の手順を順番に実行する

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

スローモーション中や一時停止中のツリーで UI をアニメーションさせる必要がある場合は、`ignore_time_scale = true` を使用します:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## フレームをまたいで処理を分散する

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

処理が現在のコールバックから抜けるだけでよい場合も、`defer()` を使用できます。

<a id="flatten-a-task-returning-method"></a>

## Task を返すメソッドを平坦化する

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

`unwrap` がない場合、結果は内側の `Task` になります。

<a id="build-a-task-from-configuration"></a>

## 設定からタスクを構築する

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` は、プレーンな値、callable、シグナル、オブジェクト、複合配列を受け付けます。詳細は [INIT 正規化](concepts.md#init-normalization) を参照してください。

<a id="bridge-a-callback-api"></a>

## コールバック API をブリッジする

```gdscript
func request_from_server() -> Task:
	var opers := Task.with_operators()
	var task: Task = opers[0]
	var complete: Callable = opers[1]
	var cancel: Callable = opers[2]

	server.finished.connect(func(data): complete.call(data), CONNECT_ONE_SHOT)
	server.failed.connect(func(): cancel.call(), CONNECT_ONE_SHOT)
	server.request()

	return task
```

<a id="retry-with-backoff"></a>

## バックオフ付きで再試行する

```gdscript
func retry(attempts: int, operation: Callable) -> Task:
	var task := Task.from_method(operation)
	for attempt: int in attempts - 1:
		task = task.then_method(func(value: Variant) -> Variant:
			return value).then_method(func(value: Variant) -> Variant:
				# This example only retries on cancellation.
				return value)
	return task
```

実運用の再試行では、通常、結果を明示的に検査する必要があります。再試行ループは通常のコルーチンに置き、各試行にタスクを使用します:

```gdscript
func retry(attempts: int, operation: Callable, cancel: Cancel = null) -> Variant:
	for attempt: int in attempts:
		var task := Task.from_method(operation)
		var result: Variant = await task.wait(cancel)
		if task.is_completed():
			return result
		await Task.wait_delay(0.5 * (attempt + 1))
	return null
```

<a id="migrate-callback-nesting"></a>

## コールバックのネストを移行する

変更前:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

変更後:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## カスタムイベントクラス

コールバックブリッジでは不十分な場合は、`CustomTask` または `CustomCancel` を使用します。完全な例については、[カスタムタスクとキャンセル](reference-custom.md) を参照してください。

<a id="distinguish-completion-from-cancellation"></a>

## 完了とキャンセルを区別する

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## 停止したカスタムタスクを回避する

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

カスタムタスクの場合は、`MonitoredCustomTask` を継承し、`is_indefinitely_pending()` を実装します。詳細は [監視](concepts.md#monitoring-and-deadlocks) を参照してください。
