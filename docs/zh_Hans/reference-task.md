[返回文档索引](index.md)

<a id="task-reference"></a>

# Task 参考

`Task` 是一个 `Awaitable`，表示一个未来才确定的值，并带有
协作式取消源。状态模型参见[概念](concepts.md)。

```gdscript
var result: Variant = await task.wait(cancel)
```

`wait()` 返回后，任务始终是已完成或已取消状态。已完成的任务返回其结果；
已取消的任务返回 `null`。

<a id="constants"></a>

## 常量

| 常量 | 用途 |
| --- | --- |
| `Task.STATE_PENDING` | 等待中，无等待者。 |
| `Task.STATE_PENDING_WITH_WAITERS` | 等待中，至少有一个等待者。 |
| `Task.STATE_COMPLETED` | 已完成；结果可用。 |
| `Task.STATE_CANCELED` | 已取消；无结果。 |
| `Task.SKIP` | 用于过滤信号参数的通配符。 |

<a id="method-index"></a>

## 方法索引

| 方法 | 返回 | 典型用例 |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | 包装一个已知值。 |
| [canceled](#taskcanceled) | `Task` | 表示失败或立即取消。 |
| [never](#tasknever) | `Task` | 让某个分支保持等待，直到收到取消。 |
| [with_operators](#taskwith_operators) | `Array` | 桥接回调/手动完成。 |
| [from_method_name](#taskfrom_method_name) | `Task` | 按名称等待方法或协程。 |
| [from_method](#taskfrom_method) | `Task` | 等待 `Callable` 或 lambda。 |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | 等待带固定参数的命名方法。 |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | 相同，参数放在数组中。 |
| [from_bound_method](#taskfrom_bound_method) | `Task` | 等待带固定参数的可调用对象。 |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | 相同，参数放在数组中。 |
| [from_signal_name](#taskfrom_signal_name) | `Task` | 等待命名信号。 |
| [from_signal](#taskfrom_signal) | `Task` | 等待 `Signal` 值。 |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | 等待匹配的信号发射。 |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | 相同，过滤器放在数组中。 |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | 等待匹配的 `Signal`。 |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | 相同，过滤器放在数组中。 |
| [from](#taskfrom) | `Task` | 规范化动态 INIT 值。 |
| [from_v](#taskfrom_v) | `Task` | 相同，INIT 放在数组中。 |
| [then_method_name](#taskthen_method_name) | `Task` | 使用命名方法继续。 |
| [then_method](#taskthen_method) | `Task` | 使用可调用对象继续。 |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | 使用绑定了参数的命名方法继续。 |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | 相同，参数放在数组中。 |
| [then_bound_method](#taskthen_bound_method) | `Task` | 使用绑定了参数的可调用对象继续。 |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | 相同，参数放在数组中。 |
| [then](#taskthen) | `Task` | 规范化动态延续操作。 |
| [then_v](#taskthen_v) | `Task` | 相同，延续操作放在数组中。 |
| [all](#taskall) | `Task` | 等待所有结果。 |
| [all_v](#taskall_v) | `Task` | 相同，使用数组。 |
| [all_settled](#taskall_settled) | `Task` | 等待所有结果落定。 |
| [all_settled_v](#taskall_settled_v) | `Task` | 相同，使用数组。 |
| [any](#taskany) | `Task` | 等待第一个完成的结果。 |
| [any_v](#taskany_v) | `Task` | 相同，使用数组。 |
| [race](#taskrace) | `Task` | 等待第一个已落定的任务。 |
| [race_v](#taskrace_v) | `Task` | 相同，使用数组。 |
| [count](#taskcount) | `Task` | 统计已完成的输入数量。 |
| [count_v](#taskcount_v) | `Task` | 相同，使用数组。 |
| [index](#taskindex) | `Task` | 第一个已完成输入的索引。 |
| [index_v](#taskindex_v) | `Task` | 相同，使用数组。 |
| [delay](#taskdelay) | `Task` | 休眠若干秒。 |
| [defer](#taskdefer) | `Task` | 在延迟调用队列末尾恢复。 |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | 在下一个空闲帧开始时恢复。 |
| [defer_idle](#taskdefer_idle) | `Task` | 在下一个空闲帧结束时恢复。 |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | 在下一个物理帧开始时恢复。 |
| [defer_physics](#taskdefer_physics) | `Task` | 在下一个物理帧结束时恢复。 |
| [unwrap](#taskunwrap) | `Task` | 展平嵌套的 Awaitable 结果。 |
| [load](#taskload) | `Task` | 在工作线程上加载资源。 |
| [http_get](#taskhttp_get) | `Task` | HTTP GET。 |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD。 |
| [http_post](#taskhttp_post) | `Task` | HTTP POST。 |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT。 |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE。 |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS。 |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH。 |
| [wait_all_v](#taskwait_all_v) | `Variant` | 在一次调用中等待 `all_v`。 |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | 在一次调用中等待 `all_settled_v`。 |
| [wait_any_v](#taskwait_any_v) | `Variant` | 在一次调用中等待 `any_v`。 |
| [wait_race_v](#taskwait_race_v) | `Variant` | 在一次调用中等待 `race_v`。 |
| [wait_count_v](#taskwait_count_v) | `Variant` | 在一次调用中等待 `count_v`。 |
| [wait_index_v](#taskwait_index_v) | `Variant` | 在一次调用中等待 `index_v`。 |
| [wait_delay](#taskwait_delay) | `Variant` | 在一次调用中等待 `delay`。 |
| [wait_defer](#taskwait_defer) | `Variant` | 在一次调用中等待 `defer`。 |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | 在一次调用中等待 `defer_idle_frame`。 |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | 在一次调用中等待 `defer_idle`。 |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | 在一次调用中等待 `defer_physics_frame`。 |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | 在一次调用中等待 `defer_physics`。 |
| [wait](#taskwait) | `Variant` | 等待此任务。 |
| [is_pending](#taskis_pending) | `bool` | 测试是否处于等待中状态。 |
| [is_completed](#taskis_completed) | `bool` | 测试是否处于已完成状态。 |
| [is_canceled](#taskis_canceled) | `bool` | 测试是否处于已取消状态。 |
| [get_state](#taskget_state) | `int` | 读取确切的状态常量。 |
| [get_name](#taskget_name) | `StringName` | 读取调试名称。 |

<a id="creation"></a>

## 创建

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

创建一个已完成的任务。

**使用场景**

* 从原本返回 `Task` 的函数中返回同步值。
* 作为 `then` 链的起点。
* 提供默认值或回退值。
* 编写无需等待的测试。

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

创建一个已取消的任务。`wait()` 返回 `null`。

**使用场景**

* 表示验证失败或操作不可用。
* 短路一个链。
* 测试取消路径。

```gdscript
func get_user(id: int) -> Task:
	if id <= 0:
		return Task.canceled()
	return Task.from_method_name(self, &"fetch_user").then_bound_method_name(self, &"parse_user", id)
```

### Task.never

```gdscript
static func never() -> Task
```

创建一个自身永远不会完成的任务。

**使用场景**

* 让某个分支保持等待，直到另一个来源取消它。
* 测试超时与取消行为。
* 在组合中保留占位槽位。

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

返回 `[task, complete: Callable, cancel: Callable]`。

**使用场景**

* 包装通过回调报告完成的 API。
* 让编辑器工具手动完成任务。
* 无需类即可构建自定义事件桥。

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

在 `complete` / `cancel` 中恰好调用其中一个，且只调用一次。

<a id="methods-and-callables"></a>

## 方法与可调用对象

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

调用命名方法，并将其返回值作为结果。如果该方法多出一个 `Callable` 参数，
则会收到任务的取消可调用对象。

**使用场景**

* 包装现有协程，例如 `load_level()`。
* 遵循 `wait()` 方法的常见约定（默认名称）。
* 将长时间运行的方法转换为可组合的值。

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

直接调用一个 `Callable`。

**使用场景**

* 使用内联 lambda。
* 包装存储在变量中的可调用对象。
* 当可调用对象已携带对象引用时，避免额外保留引用。

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

使用前置参数调用命名方法。

**使用场景**

* 复用带参数的方法。
* 偏函数应用（`load("a")`、`load("b")`）。
* 在组合中保持调用处简洁。

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

参数数组的非可变参数版本。当参数动态构建时使用它。

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

使用前置参数调用可调用对象。

**使用场景**

* 将接收者和参数绑定到 lambda。
* 将通用可调用对象转换为无参数操作。

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

参数数组的非可变参数版本。

<a id="signals"></a>

## 信号

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

等待命名信号的下一次发射。结果是信号参数的 `Array`。

**使用场景**

* 等待一次性通知。
* 等待 UI/动画/音频完成信号。
* 遵循 `completed` 信号约定（默认名称）。

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

等待一个 `Signal` 值。

**使用场景**

* 调用方已经拥有信号对象。
* 通过通用 API 传递信号。

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

等待参数与过滤器匹配的信号发射。

**使用场景**

* 等待特定实体 ID。
* 等待特定状态转换。
* 忽略无关的发射。

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

过滤器数组的非可变参数版本。

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

接收 `Signal` 值的过滤版本。

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

过滤器数组的非可变参数版本。

<a id="normalization"></a>

## 规范化

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

将动态 INIT 值规范化为任务。参见
[INIT 表](concepts.md#init-normalization)。

**使用场景**

* 构建接受值、可调用对象、信号或任务的通用 API。
* 将配置反序列化为任务源。
* 支持插件提供的任务描述。

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

`from` 的非可变参数版本。

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## 延续

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

在此任务完成后运行命名方法。

**使用场景**

* 顺序流水线：加载 → 解析 → 应用。
* 无需嵌套 await 即可对结果进行后处理。
* 将每个步骤保持为命名方法。

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

如果此任务被取消，则不会调用延续操作，返回的任务也会被取消。

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

在此任务完成后运行可调用对象。

**使用场景**

* 内联转换。
* 将结果转换为另一种形式。
* 启动需要上一个结果的协程。

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

完成后使用前置参数运行命名方法。

**使用场景**

* 复用带参数的后处理方法。
* 将配置传递给下一步。

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

参数数组的非可变参数版本。

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

完成后使用前置参数运行可调用对象。

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

参数数组的非可变参数版本。

### Task.then

```gdscript
func then(...init: Array) -> Task
```

规范化动态延续操作。它接受值、任务、带 `wait()` 方法的对象、
可调用对象或复合描述。

**使用场景**

* 根据数据构建流水线。
* 无需执行工作时，以普通值继续。
* 分派到合适的 `then_*` 变体。

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

`then` 的非可变参数版本。

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## 组合器

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

等待所有输入完成。结果：按输入顺序排列的结果 `Array`。
任一输入取消时取消。空输入会以 `[]` 完成。

**使用场景**

* 并行运行独立工作。
* 在进入场景前加载多个资源。
* 收集来自多个服务的结果。

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
])
```

### Task.all_v

```gdscript
static func all_v(init_array: Array) -> Task
```

`all` 的非可变参数版本。

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

等待所有输入落定，无论完成还是取消。结果：`Task` 对象组成的 `Array`。
不会因输入而取消。

**使用场景**

* 即使某些步骤失败，也运行所有清理或验证步骤。
* 报告每个条目的成功/失败。
* 检查失败情况而不中止整批操作。

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

`all_settled` 的非可变参数版本。

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

以第一个**已完成**输入的结果完成。所有输入取消时取消。空输入会取消。

**使用场景**

* 采用最快的成功响应。
* 尝试多个镜像或缓存。
* 等待多个备选信号之一。

```gdscript
var result: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data"),
	Task.http_get("https://backup.example/data"),
])
```

### Task.any_v

```gdscript
static func any_v(init_array: Array) -> Task
```

`any` 的非可变参数版本。

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

当第一个输入**落定**时完成，即使该输入已被取消。
结果是以 `Task` 形式表示的已落定输入。空输入会永远保持等待中。

**使用场景**

* 检测哪个操作最先结束，包括失败情况。
* 实现将失败也作为信息的先完成模式。
* 当需要为挂起的空 race 设置边界时，可与 `Cancel.timeout` 结合使用。

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
elif winner.is_canceled():
	print("first operation failed")
```

### Task.race_v

```gdscript
static func race_v(init_array: Array) -> Task
```

`race` 的非可变参数版本。

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

等待所有输入落定，并返回已完成输入的数量。

**使用场景**

* 报告 N 个操作中有多少个成功。
* 评估部分成功情况。
* 无需保留每个任务即可汇总批量结果。

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

`count` 的非可变参数版本。

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

以第一个已完成输入的从零开始的索引完成。如果所有输入都取消，则取消。
空输入会取消。

**使用场景**

* 得知哪个备选方案成功。
* 按位置选择匹配的资源或端点。
* 诊断哪个信号先触发。

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

`index` 的非可变参数版本。

<a id="timing"></a>

## 计时

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

等待 `timeout` 秒。结果为 `timeout`。负的超时会取消；
零会立即以 `0.0` 完成。

**使用场景**

* 节奏控制：冷却、动画延迟、重试退避。
* 结合 `Task.any` 在超时后提供回退。
* 使用 `Cancel.timeout` 取消被等待的任务本身。
* 在继续流水线之前延迟。

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

在当前延迟调用队列末尾完成。结果：`null`。

**使用场景**

* 让当前信号/回调结束后再继续。
* 避免在容器被修改时重入该容器。
* 将很长的同步循环拆分为多个轮次。

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

在下一个空闲帧开始时完成。结果：处理增量（process delta）。

**使用场景**

* 等待一帧渲染完成。
* 与由 `_process` 驱动的视觉表现同步。
* 在测试中进行计时测量。

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

在下一个空闲帧结束时完成。结果：处理增量（process delta）。

**使用场景**

* 等待该帧的所有空闲处理执行完毕。
* 将工作推迟到布局/动画更新稳定之后。

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

在下一个物理帧开始时完成。结果：物理增量（physics delta）。

**使用场景**

* 与物理处理同步。
* 测量物理帧计时。

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

在下一个物理帧结束时完成。结果：物理增量（physics delta）。

**使用场景**

* 在继续之前等待物理求解完成。
* 将更改推迟到物理回调之后。

<a id="results"></a>

## 结果

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

解包嵌套的 `Awaitable` 结果。`0` 会包装当前任务但不解包；
负的深度会取消。

**使用场景**

* 方法返回 `Task`，而调用方想要其值。
* 展平嵌套的组合。
* 规范化异构 API。

```gdscript
var value: Variant = await Task
	.completed(Task.completed(123))
	.unwrap()
	.wait()
```

## I/O

### Task.load

```gdscript
static func load(resource_path: String, resource_type: StringName, cache_mode := ResourceLoader.CACHE_MODE_IGNORE) -> Task
```

在工作线程上加载资源。成功时以资源完成，出错时取消。

**使用场景**

* 加载场景/资源而不阻塞主线程。
* 使用 `all` 并行加载多个资源。
* 在转场前预加载资源。

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

HTTP 工厂方法共享相同的结果格式：

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

负超时会取消；`0` 表示无超时。诸如 `404` 的错误状态码仍会以响应完成；
只有请求失败和超时才会取消。

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**使用场景：** 获取 JSON/API 数据、轮询端点、下载文件。

```gdscript
var response: Variant = await Task.http_get("https://example.com/api", [], 5.0).wait()
if response.status_code != 200:
	push_warning(response.body.get_string_from_utf8())
else:
	var data: Variant = JSON.parse_string(response.body.get_string_from_utf8())
```

### Task.http_head

```gdscript
static func http_head(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**使用场景：** 检查资源是否存在，读取响应头而不下载正文。

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用场景：** 提交表单、创建资源、发送 JSON（`body` 为字符串）。

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用场景：** 替换资源、上传完整文档。

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用场景：** 删除资源、随删除请求发送正文。

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用场景：** 发现允许的方法（CORS 风格预检）、检查 API 能力。

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用场景：** 部分更新资源、发送最小变更文档。

<a id="wait-helpers"></a>

## 等待辅助方法

这些方法会在一次调用中创建任务并等待它。每个方法都接受一个可选的最后一个参数
`cancel: Cancel`。当你不需要在之后检查任务时使用它们；当你需要
`is_completed()` / `is_canceled()` 时，请显式创建任务。

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `all_v`。返回结果数组；如果被取消则返回 `null`。

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `all_settled_v`。返回任务数组；如果被取消则返回 `null`。

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `any_v`。返回第一个完成的结果；如果被取消则返回 `null`。

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `race_v`。返回第一个已落定的任务；如果外层等待被取消则返回 `null`。

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `count_v`。返回已完成数量；如果被取消则返回 `null`。

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `index_v`。返回第一个完成的索引；如果被取消则返回 `null`。

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

等待 `delay`。返回延迟值；如果被取消则返回 `null`。

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

等待 `defer`。无论完成还是取消都返回 `null`；如果需要区分，请直接使用
`Task.defer()`。

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

等待 `defer_idle_frame`。返回处理增量（process delta）；如果被取消则返回 `null`。

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

等待 `defer_idle`。返回处理增量（process delta）；如果被取消则返回 `null`。

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

等待 `defer_physics_frame`。返回物理增量（physics delta）；如果被取消则返回 `null`。

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

等待 `defer_physics`。返回物理增量（physics delta）；如果被取消则返回 `null`。

<a id="inspection"></a>

## 检查

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

等待任务落定。返回结果；如果被取消则返回 `null`。

**使用场景**

* 读取信号/方法的结果。
* 汇合组合结果。
* 应用超时或外部取消。

必须与 `await` 一起使用。如果任务已经落定，它会立即返回。

### Task.is_pending

```gdscript
func is_pending() -> bool
```

当任务既未完成也未取消时为 `true`。

**使用场景**

* 避免启动重复工作。
* 判断任务是否仍需要取消源。
* 在测试中断言初始状态。

### Task.is_completed

```gdscript
func is_completed() -> bool
```

当有可用结果时为 `true`。

**使用场景**

* 区分已完成的 `null` 结果与取消。
* 在唤醒后检查任务。
* 验证批量结果。

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

当任务已被取消时为 `true`。

**使用场景**

* 报告超时/失败。
* 分支执行清理逻辑。
* 在测试中断言取消。

### Task.get_state

```gdscript
func get_state() -> int
```

返回 `Task.STATE_*` 常量之一。

**使用场景**

* 日志记录与诊断。
* 区分两种等待中状态。
* 序列化状态的协议代码。

### Task.get_name

```gdscript
func get_name() -> StringName
```

返回调试名称，例如 `&"Task.delay"`。该名称不唯一。

**使用场景**

* 日志消息。
* 调试器标签。
* 测试断言。
