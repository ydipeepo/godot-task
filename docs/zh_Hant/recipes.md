[回到文件索引](index.md)

<a id="recipes"></a>

# 範例

以下是常見情境的具體模式。如需簽章與完整行為，請參閱
[Task 參考](reference-task.md) 和 [Cancel 參考](reference-cancel.md)。

<a id="wrap-a-method-or-coroutine"></a>

## 包裝方法或協程

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

當方法不接受任何參數時，請使用 `Task.from_method_name(self, &"load_level")`。

<a id="wrap-a-one-shot-signal"></a>

## 包裝一次性訊號

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

結果是訊號參數的陣列。如果你需要區分逾時與已完成的訊號，請檢查任務狀態。

<a id="wait-for-a-specific-signal-argument"></a>

## 等待特定的訊號參數

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## 為方法提供取消功能

方法可以接受一個額外的 `Callable` 參數。呼叫它即可取消任務。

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

## 平行執行獨立工作

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` 會快速失敗：只要有一個輸入被取消，彙總任務就會取消。當每個項目都必須嘗試時，請使用
`all_settled`。

<a id="run-everything-and-inspect-each-outcome"></a>

## 執行所有作業並檢查每個結果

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

## 使用最快的成功結果

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` 會忽略已取消的輸入，直到所有輸入都被取消。

<a id="detect-the-first-settled-operation"></a>

## 偵測第一個進入結束狀態的作業

當失敗也算是一種結果時，請使用 `race`。勝出者會以 `Task` 形式傳回。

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

## 為任何等待加上逾時

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

當你需要知道任務本身已被取消時，這個做法會比 `Task.any(task, Task.delay(t))` 更適合。

<a id="cancel-a-whole-chain"></a>

## 取消整條鏈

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

當取消請求發生時，彙總任務會被取消，而串聯流程會停止待處理的子等待。

<a id="sequence-ui-steps"></a>

## 依序執行 UI 步驟

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

當 UI 必須在慢動作或暫停的場景樹中播放動畫時，請使用 `ignore_time_scale = true`：

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## 將工作分散到多個影格

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

當工作只需要離開目前的回呼時，`defer()` 也適用。

<a id="flatten-a-task-returning-method"></a>

## 攤平會傳回任務的方法

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

若不使用 `unwrap`，結果會是內部的 `Task`。

<a id="build-a-task-from-configuration"></a>

## 從設定建立任務

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` 接受純值、可呼叫物件、訊號、物件與複合陣列。請參閱 [INIT 正規化](concepts.md#init-normalization)。

<a id="bridge-a-callback-api"></a>

## 橋接回呼 API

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

## 以退避方式重試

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

正式環境的重試通常需要明確檢查結果。請將重試迴圈保留在一般協程中，並為每次嘗試使用任務：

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

## 遷移巢狀回呼

之前：

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

之後：

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## 自訂事件類別

當回呼橋接不敷使用時，請使用 `CustomTask` 或 `CustomCancel`。完整範例請參閱
[自訂任務與取消](reference-custom.md)。

<a id="distinguish-completion-from-cancellation"></a>

## 區分完成與取消

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## 避免自訂任務卡住

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

對於自訂任務，請衍生自 `MonitoredCustomTask` 並實作
`is_indefinitely_pending()`；請參閱 [監控](concepts.md#monitoring-and-deadlocks)。
