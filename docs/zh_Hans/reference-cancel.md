[返回文档索引](index.md)

<a id="cancel-reference"></a>

# Cancel 参考

`Cancel` 是一种单向取消请求。它初始处于 pending 状态，只会变为 requested 一次，并且永远不会回到 pending。

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

有关取消语义，请参阅[概念](concepts.md#cancellation)。

<a id="members"></a>

## 成员

### Cancel.SKIP

用于过滤信号参数的通配符值。

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

当请求取消时，会恰好触发一次。当请求可能已经发生时，优先使用
`is_requested()`。

**用例**

* 当取消源触发时立即运行清理。
* 更新 UI（启用/禁用按钮）。
* 将 `Cancel` 桥接到另一个系统。

<a id="method-index"></a>

## 方法索引

| 方法 | 返回 | 典型用例 |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | 一个已经请求取消的源。 |
| [with_operators](#cancelwith_operators) | `Array` | 手动/外部取消。 |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | 当命名信号触发时取消。 |
| [from_signal](#cancelfrom_signal) | `Cancel` | 当 `Signal` 触发时取消。 |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | 在匹配的信号发出时取消。 |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | 同上，过滤条件放在数组中。 |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | 针对 `Signal` 的过滤变体。 |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | 同上，过滤条件放在数组中。 |
| [from](#cancelfrom) | `Cancel` | 规范化动态 INIT 值。 |
| [from_v](#cancelfrom_v) | `Cancel` | 同上，使用 INIT 数组。 |
| [timeout](#canceltimeout) | `Cancel` | 截止时间。 |
| [deferred](#canceldeferred) | `Cancel` | 在当前帧结束时取消。 |
| [merged](#cancelmerged) | `Cancel` | 组合取消源。 |
| [merged_v](#cancelmerged_v) | `Cancel` | 同上，使用数组。 |
| [is_requested](#cancelis_requested) | `bool` | 读取取消状态。 |
| [get_name](#cancelget_name) | `StringName` | 调试名称。 |

<a id="creation"></a>

## 创建

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

创建一个已经请求取消的 `Cancel`。

**用例**

* 表示立即中止。
* 短路一个返回 `Cancel` 的方法。
* 测试取消路径。

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

返回 `[cancel, request: Callable]`。

**用例**

* 桥接非信号事件（方法调用、UI 操作）。
* 让编辑器工具手动请求取消。
* 在不定义类的情况下构建自定义取消。

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

调用 `request` 一次。后续调用会被忽略。

<a id="signal-sources"></a>

## 信号源

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

当命名信号触发时请求取消。

**用例**

* 当节点退出场景树或对话框关闭时取消任务。
* 使用现有的 `completed` 信号（默认名称）。
* 将长时间运行的等待与生命周期信号绑定。

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

当 `Signal` 触发时请求取消。

**用例**

* 调用方已经拥有信号对象。
* 通过通用 API 转发信号。

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

在匹配的信号发出时请求取消。

**用例**

* 仅在特定项被移除时取消。
* 忽略无关的状态变化。
* 按 id 过滤，对其余参数使用 `Cancel.SKIP`。

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

用于过滤数组的非可变参数变体。

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

接受 `Signal` 值的过滤变体。

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

用于过滤数组的非可变参数变体。

<a id="normalization"></a>

## 规范化

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

将动态 INIT 值规范化为取消对象。请参阅
[Cancel INIT 表](concepts.md#init-normalization)。

**用例**

* 构建通用的取消 API。
* 接受信号、对象、取消对象或任务描述。
* 支持插件提供的取消源。

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

非可变参数变体。传入 `from` 原本会接收的参数数组：

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## 时序与组合

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

在 `timeout_` 秒后请求取消。值为 `0` 或更小会立即请求取消。

**用例**

* 为网络请求或长时间等待设置上限。
* 实现重试截止时间。
* 防范自定义任务卡住。

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

在当前帧结束时请求取消。

**用例**

* 在当前回调完成后取消。
* 避免在容器被修改时取消。
* 测试“一回合后取消”的行为。

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

当任意输入请求取消时请求取消。空的 `merged()` 已经请求取消。

**用例**

* 组合超时、UI 取消按钮和生命周期信号。
* 让多个系统停止同一个任务。
* 集中管理某个界面的取消源。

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

用于 INIT 值数组的非可变参数变体。

<a id="inspection"></a>

## 检查

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

一旦请求取消，就为 `true`。永远不会变回 `false`。

**用例**

* 检查清理是否已经运行。
* 避免在取消后安排更多工作。
* 在测试中断言状态。

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

返回调试名称，例如 `&"Cancel.timeout"`。该名称不唯一。

**用例**

* 日志记录。
* 调试器标签。
* 测试断言。
