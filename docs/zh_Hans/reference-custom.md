[返回文档索引](index.md)

<a id="custom-tasks-and-cancels"></a>

# 自定义任务与取消源

内置工厂覆盖了大多数情况。当外部事件或资源需要自己的类型时，请从这些类派生。

| 基类 | 适用场景 |
| --- | --- |
| `CustomTask` | 需要自定义 `Task` 实现时。 |
| `CustomCancel` | 需要自定义取消源时。 |
| `MonitoredCustomTask` | 自定义任务可能死锁，且应被检测时。 |
| `MonitoredCustomCancel` | 自定义取消源可能卡住，且应被检测时。 |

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

`CustomTask` 实现了 `Task` 的状态维护。你需要提供：

* 传给构造函数的调试名称；
* 调用 `release_complete(result)` 或 `release_cancel()` 的事件；
* `finalize()` 清理逻辑。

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

### 规则

* 恰好调用一次 `release_complete` 或 `release_cancel`。
* 任务结束后会恰好调用一次 `finalize()`。不要自行调用它。
* 在 `finalize()` 中断开信号并释放资源。
* `CustomTask` 初始为挂起状态。在你释放它之前，它不会完成。
* 如果等待另一个 `CustomTask`，请使用 `temporary_wait` / `temporary_release`。
* 如果等待普通 `Task`，请将 `get_cascade_cancel()` 作为取消源传入。

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

返回传给 `super(name)` 的名称。实现 `Task.get_name`。

**使用场景：** 日志、调试器标签、测试断言。

### CustomTask.get_state

```gdscript
func get_state() -> int
```

返回由 `CustomTask` 维护的状态。

**使用场景：** 需要精确状态的诊断和日志记录。

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

返回一个共享取消源，当此任务结束（无论是完成还是取消）时，该取消源会被请求。
如果任务已经结束，则返回的取消源已经处于请求状态。

**使用场景**

* 将其传给子级 `Task.wait(cancel)`，以便父任务结束时子任务停止。
* 防止组合器和自定义任务中出现孤立的等待。
* 当只需要父任务结果时停止后台工作。

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

不要手动请求返回的取消源。

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

等待直到调用 `release_complete` 或 `release_cancel`。取消请求会通过 `release_cancel` 取消此任务。

**使用场景：** 调用方可以像等待内置任务一样等待自定义任务。

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

存储结果，转换为已完成状态，并唤醒等待者。

**使用场景**

* 当外部操作成功时完成。
* 发布手动管道的最终值。
* 从自定义事件桥接返回一个值。

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

转换为已取消状态并唤醒等待者。`wait()` 返回 `null`。

**使用场景**

* 使外部操作失败。
* 当所需对象消失时中止。
* 实现自定义超时或校验失败。

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

等待另一个 `CustomTask`，而不在其上注册调用方的取消源。将 `self` 作为 `object` 传入。

**使用场景**

* 组合自定义任务而不干扰内部任务的等待者。
* 从多个自定义任务等待一个共享任务。
* 使用 `temporary_release` 释放特定等待者。

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

每次调用都必须与 `temporary_release` 配对，通常是在 `finalize()` 中。

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

释放由 `temporary_wait(object)` 创建的等待。在 `temporary_wait` 之前发生的释放会被记住，因此该等待会立即返回。

**使用场景**

* 取消依赖项而不取消内部任务。
* 在 `finalize()` 中清理。
* 在丢弃依赖项的同时让任务结束。

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

任务结束时恰好调用一次的清理钩子。

**使用场景**

* 断开信号。
* 释放工作节点/定时器。
* 释放 `temporary_wait` 引用。

不要直接调用它。

<a id="complete-example-signal-backed-custom-task"></a>

### 完整示例：由信号驱动的自定义任务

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

### 完整示例：组合自定义任务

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

`CustomCancel` 实现了 `Cancel` 的状态维护。你需要提供：

* 传给构造函数的调试名称；
* 调用 `request()` 的事件；
* `finalize()` 清理逻辑。

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### 规则

* 事件发生时调用 `request()`。后续调用会被忽略。
* `requested` 只会发出一次。
* 请求之后会恰好调用一次 `finalize()`。不要自行调用它。
* 在 `finalize()` 中断开信号并释放资源。

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

返回是否已请求取消。

**使用场景：** 取消后避免启动新工作、在测试中断言状态、保护清理逻辑。

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

返回传给 `super(name)` 的名称。

**使用场景：** 日志、调试器标签、测试断言。

### CustomCancel.request

```gdscript
func request() -> void
```

请求取消，发出 `requested`，并调用一次 `finalize()`。

**使用场景**

* 按钮或输入操作请求取消。
* 生命周期对象被释放。
* 自定义协议收到中止消息。

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

请求之后恰好调用一次的清理钩子。

**使用场景**

* 断开源信号。
* 释放定时器或工作对象。
* 清除引用。

不要直接调用它。

<a id="complete-example-custom-cancel-from-a-method"></a>

### 完整示例：通过方法创建自定义取消源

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

`MonitoredCustomTask` 是一种 `CustomTask`，会向插件监视器报告死锁。当某个 bug 可能导致任务永远挂起时，请使用它。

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

在任务挂起期间定期调用。仅当未来没有任何事件能使其结束时才返回 `true`。在 `is_indefinitely_pending()` 连续 `godot_task/monitor/confirm_frames` 次检查（默认 `2` 次）都返回 `true` 后，监视器会调用 `release_cancel()`。

**使用场景**

* 检测已释放的信号所有者。
* 检测丢失的工作对象/连接。
* 检测状态机中的不可能状态。

不要将其用作普通超时逻辑；请改用 `Cancel.timeout`。

## MonitoredCustomCancel

`MonitoredCustomCancel` 是一种会报告死锁的 `CustomCancel`。当取消源不再可能触发时，从 `is_indefinitely_pending()` 返回 `true`。在连续配置次数（`godot_task/monitor/confirm_frames`，默认 `2` 次）返回 `true` 后，监视器会调用 `request()`。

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

## 自定义实现检查清单

1. 在 `_init` 中调用 `super(name)`。
2. 恰好完成或取消一次。
3. 实现 `finalize()`。
4. 断开你连接过的信号。
5. 对普通 `Task` 子级使用 `get_cascade_cancel()`。
6. 对 `CustomTask` 子级使用 `temporary_wait` / `temporary_release`。
7. 如果可能永远等待，请从受监视变体派生，并让 `is_indefinitely_pending()` 在连续检查中都返回 `true`。
8. 为完成、取消和清理路径添加测试。
