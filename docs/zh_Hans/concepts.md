[返回文档索引](index.md)

<a id="concepts"></a>

# 概念

本页说明该 API 背后的模型。有关各方法的详细信息，请参阅
[Task 参考](reference-task.md) 和 [Cancel 参考](reference-cancel.md)。

## Awaitable

`Awaitable` 是最小接口：

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

必须使用 `await` 调用 `wait()`。它返回：

* 操作**完成**时的结果；
* 操作**被取消**时的 `null`。

`Task` 是主要实现。不要直接实现 `Awaitable`；请改为从
[CustomTask](reference-custom.md) 派生。

<a id="task-lifecycle"></a>

## 任务生命周期

```mermaid
stateDiagram-v2
    state "STATE_PENDING" as Pending
    state "STATE_PENDING_WITH_WAITERS" as PendingWithWaiters
    state "STATE_COMPLETED" as Completed
    state "STATE_CANCELED" as Canceled

    [*] --> Pending
    Pending --> PendingWithWaiters: wait()
    PendingWithWaiters --> PendingWithWaiters: more waiters
    Pending --> Completed: complete
    PendingWithWaiters --> Completed: complete
    Pending --> Canceled: cancel
    PendingWithWaiters --> Canceled: cancel
    Completed --> [*]
    Canceled --> [*]
```

一个 `Task` 始终处于且仅处于一种状态：

| 常量 | 值 | 含义 | 终态 |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | 尚无结果，没有调用方在等待。 | 否 |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | 尚无结果，至少有一个调用方正在 `wait()` 中。 | 否 |
| `Task.STATE_COMPLETED` | 2 | 结果可用。 | 是 |
| `Task.STATE_CANCELED` | 3 | 没有结果。 | 是 |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

任务一旦完成或取消，就不会再改变。执行
`await task.wait(...)` 之后，任务始终要么已完成，要么已取消。

<a id="reading-the-result"></a>

### 读取结果

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

已完成的任务可能合法地返回 `null`。当 `null` 是有效结果时，
等待之后务必检查 `is_completed()` / `is_canceled()`。这也适用于
`all_settled()`，它返回的是 `Task` 对象数组，而不是原始值。

<a id="inspection"></a>

### 检查

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

请使用 `is_pending()`，而不是手动与两个 pending 常量进行比较。

<a id="cancellation"></a>

## 取消

```mermaid
sequenceDiagram
    participant Caller
    participant Task
    participant Cancel

    Caller->>Task: await task.wait(cancel)
    Task->>Cancel: observe requested
    Cancel-->>Task: requested
    Task->>Task: STATE_CANCELED
    Task-->>Caller: null
```

`Cancel` 是单向请求：

```text
pending -> requested (terminal)
```

它是协作式的。任务会观察传递给 `wait()` 的 cancel：

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

当任务仍处于 pending 状态而 cancel 请求取消时：

1. `wait()` 返回 `null`。
2. 任务状态变为 `STATE_CANCELED`。
3. 任务拥有的任何资源都会被清理。

如果任务已经完成，传入一个已经请求取消的 cancel 不会丢弃结果；
`wait()` 会立即返回已存储的结果。

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### 取消是任务的一部分，而不仅仅是等待

取消等待即取消任务。这是有意为之：已取消的 `Task` 是一个
其他任务可以观察的已确定值。这也意味着，在任务的等待被取消后，
不应再复用该任务。

<a id="combining-cancellation-sources"></a>

### 合并取消源

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

空的 `Cancel.merged()` 已经处于已请求状态。只要任意一个输入被请求，
`Cancel.merged(a, b)` 就会被请求。

<a id="propagating-cancellation-through-a-chain"></a>

### 通过链传播取消

当一个任务等待另一个任务，并且父任务确定时应停止子任务，
请使用 `CustomTask.get_cascade_cancel()`：

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

当父任务完成**或**取消时，返回的 cancel 会被请求。当组合中
只需要一个分支时，这可以防止出现孤立的子任务等待。

对于等待另一个 `CustomTask` 的自定义任务，请使用
`temporary_wait(self)` / `temporary_release(self)`，而不是 `wait()`。参见
[自定义任务与取消](reference-custom.md)。

<a id="task-sources"></a>

## 任务来源

<a id="completed-canceled-and-never"></a>

### 已完成、已取消与永不完成

| 工厂方法 | 状态 | 结果 |
| --- | --- | --- |
| `Task.completed(value)` | 已完成 | `value` |
| `Task.canceled()` | 已取消 | `null` |
| `Task.never()` | 待处理 | 没有 `Cancel` 就永不完成 |
| `Task.with_operators()` | 待处理 | 由返回的可调用对象决定 |

`Task.with_operators()` 返回 `[task, complete, cancel]`。请只调用
`complete` 或 `cancel` 中的一个，并且只调用一次。

<a id="methods-and-coroutines"></a>

### 方法与协程

`Task.from_method` / `from_method_name` 会调用该方法，并将其返回值
作为结果。方法可以是协程（在其中使用 `await`）。

如果方法接受一个额外的 `Callable` 作为最后一个参数，任务会传入
其取消可调用对象：

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

绑定变体会将提供的参数前置：

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### 信号

由信号支持的任务会在下一次发射时完成。其结果是一个包含信号参数的 `Array`：

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

过滤变体等待匹配的发射：

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* 过滤器大小必须与信号参数数量匹配。
* `Task.SKIP` / `Cancel.SKIP` 匹配该参数的任意值。
* 未使用过滤器时，第一次发射胜出。

<a id="delay-and-frame-boundaries"></a>

### 延迟与帧边界

| 工厂方法 | 完成时机 | 结果 |
| --- | --- | --- |
| `Task.delay(t)` | `t` 秒后 | `t` |
| `Task.defer()` | 当前延迟队列结束时 | `null` |
| `Task.defer_idle_frame()` | 下一个空闲帧开始时 | process delta |
| `Task.defer_idle()` | 下一个空闲帧结束时 | process delta |
| `Task.defer_physics_frame()` | 下一个物理帧开始时 | physics delta |
| `Task.defer_physics()` | 下一个物理帧结束时 | physics delta |

超时为负数的 `Task.delay` 返回一个已取消的任务；超时为零则立即以 `0.0` 完成。
`ignore_pause` 和 `ignore_time_scale` 会转发给底层的 `SceneTreeTimer`。

<a id="resource-loads-and-http"></a>

### 资源加载与 HTTP

`Task.load` 使用工作线程，并以加载的资源完成。
`Task.http_*` 使用 `HTTPRequest`，并以结果字典完成：

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

两者都会在失败时取消。诸如 `404` 之类的 HTTP 错误状态码仍会
以响应体完成；只有请求失败和超时才会取消任务。

<a id="composition-semantics"></a>

## 组合语义

```mermaid
flowchart TD
    Start["Multiple INIT values"] --> NeedAll{"Need every result?"}
    NeedAll -->|Yes| FailFast{"Cancel on first failure?"}
    FailFast -->|Yes| All["Task.all"]
    FailFast -->|No| AllSettled["Task.all_settled"]
    NeedAll -->|No| First{"Only the first completion?"}
    First -->|Yes| Any["Task.any"]
    First -->|No| Race["Task.race"]
    Start -->|"Count or index"| Aggregate["Task.count / Task.index"]
```

### all

当**所有**输入完成时完成。结果是一个按输入顺序排列的 `Array`。
任意输入取消时取消。空输入以 `[]` 完成。

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

当**所有**输入都已确定（无论完成还是取消）时完成。
结果是一个由 `Task` 对象组成的 `Array`。空输入以 `[]` 完成。

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

以**第一个完成的**输入的结果完成。当所有输入都取消时取消。
空输入立即取消。

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

当**任意**输入确定时完成，包括已取消的输入。结果是作为 `Task`
的已确定输入，而不是其原始值。空输入会永远保持待处理状态。

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

与 `any` 的区别：`any` 等待**已完成**的值，并忽略已取消的输入，
直到所有输入都取消；`race` 接受第一个**已确定**的输入，
即使该输入已取消。

<a id="count-and-index"></a>

### count 与 index

`count` 在所有输入确定后，以已完成输入的数量完成。
`index` 以第一个已完成输入的从零开始的索引完成，并在所有输入都取消时取消。

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### 空输入摘要

| 工厂方法 | 空输入行为 |
| --- | --- |
| `all` | 以 `[]` 完成 |
| `all_settled` | 以 `[]` 完成 |
| `any` | 取消 |
| `race` | 永远待处理 |
| `count` | 以 `0` 完成 |
| `index` | 取消 |
| `Cancel.merged` | 立即被请求 |

<a id="init-normalization"></a>

## INIT 归一化

`Task.from(...)` 按以下优先级归一化其参数。位置越靠下的行优先级越低。

| INIT | 分派 |
| --- | --- |
| `Object, String, Array` | 如果方法存在，则使用 `from_bound_method_name`；否则，如果信号存在，则使用 `from_filtered_signal_name` |
| `Object, String` | 如果方法存在，则使用 `from_method_name`；否则，如果信号存在，则使用 `from_signal_name` |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | 包装该任务；已经取消的任务会变为已取消 |
| `Object` | 如果它有 `wait()`，则使用 `from_method_name(object, &"wait")`；否则使用 `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| 普通值 | `completed(value)` |

`Task.then(...)` 使用相同的思路，但会分派到对应的
`then_*` 方法。

`Cancel.from(...)` 有自己的归一化规则：

| INIT | 分派 |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | 包装它；已经请求的 cancel 会变为已请求状态 |
| `Object` | `from_signal_name(object, &"completed")` |
| 空 | `canceled()` |
| 其他任何内容 | 已请求的 cancel（并输出一条错误消息） |

<a id="monitoring-and-deadlocks"></a>

## 监控与死锁

```mermaid
flowchart TD
    Frame["Once per frame"] --> Patrol["Patrol monitored objects"]
    Patrol --> Pending{"Still pending?"}
    Pending -->|No| Drop["Remove from patrol"]
    Pending -->|Yes| Check{"is_indefinitely_pending()?"}
    Check -->|No| Reset["Reset strike count"]
    Check -->|Yes| Strike["Increment strike count"]
    Strike --> Confirm{"strikes >= confirm_frames?"}
    Confirm -->|No| Keep["Keep monitoring"]
    Confirm -->|Yes| Settle["Cancel task / request cancel"]
    Settle --> Follow{"Follow-up passes left?"}
    Follow -->|Yes| Patrol
    Follow -->|No| Frame
```

可能永远等待的自定义任务和 cancel 应从
`MonitoredCustomTask` / `MonitoredCustomCancel` 派生，并实现
`is_indefinitely_pending()`。

插件每帧检查一次处于 pending 状态的受监控对象。只有当
`is_indefinitely_pending()` 在连续
`godot_task/monitor/confirm_frames` 次检查中返回 `true`（默认 `2`）后，
才会确认发生死锁。确认后：

* 受监控的任务会通过 `release_cancel()` 被取消；
* 受监控的 cancel 会通过 `request()` 被请求。

检测到死锁后，监控器可以在同一帧内最多运行
`godot_task/monitor/max_recursion` 次后续巡查，以确定那些
依赖于死锁任务的任务。

监控由 `godot_task/monitor/*` 项目设置控制。它是针对缺陷的
安全网，而不是正常的控制流机制。

<a id="errors-and-debug-settings"></a>

## 错误与调试设置

工厂方法会校验其输入。出错时，它们会打印一条插件消息
（除非启用了 `godot_task/debug/suppress_error_message`），
并返回一个已取消的任务/cancel，而不是抛出异常。

严格的方法和信号验证可以提前拒绝签名：

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## 内部类

名称以下划线开头的类和文件（例如
`_Autoload.gd`、`_Completed.gd`、`_From*.gd`）属于实现细节。
请改用公开的工厂方法和扩展基类。
