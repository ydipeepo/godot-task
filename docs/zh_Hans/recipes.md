[返回文档索引](index.md)

<a id="recipes"></a>

# 常见模式

针对常见场景的具体模式。有关签名和完整行为，请参阅
[Task 参考](reference-task.md) 和 [Cancel 参考](reference-cancel.md)。

<a id="wrap-a-method-or-coroutine"></a>

## 包装方法或协程

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

当方法不接受参数时，请使用 `Task.from_method_name(self, &"load_level")`。

<a id="wrap-a-one-shot-signal"></a>

## 包装一次性信号

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

结果是信号参数组成的数组。如果需要区分超时与信号已完成，请检查任务状态。

<a id="wait-for-a-specific-signal-argument"></a>

## 等待特定的信号参数

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## 为方法提供取消能力

方法可以额外接受一个 `Callable` 参数。调用它即可取消任务。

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

## 并行运行独立工作

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` 会快速失败：如果某个输入取消，聚合任务就会取消。当必须尝试每一项时，请使用
`all_settled`。

<a id="run-everything-and-inspect-each-outcome"></a>

## 运行所有任务并检查每个结果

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

## 使用最快的成功结果

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` 会忽略已取消的输入，直到所有输入都取消为止。

<a id="detect-the-first-settled-operation"></a>

## 检测最先落定的操作

当失败也算一种结果时，请使用 `race`。获胜者会以 `Task` 形式返回。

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

## 为任意等待添加超时

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

当你需要知道任务本身是否被取消时，优先使用此方式，而不是
`Task.any(task, Task.delay(t))`。

<a id="cancel-a-whole-chain"></a>

## 取消整条链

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

当取消请求触发时，聚合任务会被取消，级联会停止挂起的子等待。

<a id="sequence-ui-steps"></a>

## 按顺序执行 UI 步骤

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

当 UI 必须在慢动作或暂停的场景树期间进行动画时，请使用
`ignore_time_scale = true`：

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## 将工作分散到多帧

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

当工作只需要离开当前回调时，`defer()` 也适用。

<a id="flatten-a-task-returning-method"></a>

## 展平返回 Task 的方法

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

如果不使用 `unwrap`，结果就是内部的 `Task`。

<a id="build-a-task-from-configuration"></a>

## 从配置构建任务

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` 接受普通值、可调用对象、信号、对象和复合数组。请参阅
[INIT 归一化](concepts.md#init-normalization)。

<a id="bridge-a-callback-api"></a>

## 桥接回调式 API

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

## 带退避的重试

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

生产环境中的重试通常需要显式检查结果。将重试循环保留在普通协程中，并为每次尝试使用任务：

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

## 迁移回调嵌套

之前：

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

之后：

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## 自定义事件类

当回调桥接不够用时，请使用 `CustomTask` 或 `CustomCancel`。完整示例请参阅
[自定义任务与取消](reference-custom.md)。

<a id="distinguish-completion-from-cancellation"></a>

## 区分完成与取消

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## 避免自定义任务卡住

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

对于自定义任务，请从 `MonitoredCustomTask` 派生，并实现
`is_indefinitely_pending()`；请参阅 [监控](concepts.md#monitoring-and-deadlocks)。
