[返回 README](../../README.zh_Hans.md)

<a id="godot-task-documentation"></a>

# Godot Task 文档

Godot Task 是一个 GDScript 插件，为信号、协程、计时器、资源加载和 HTTP 请求提供统一的可等待抽象。它专为伪异步代码而设计，在这类代码中，回调原本会层层嵌套。

```gdscript
var result: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_signal_name(self, &"completed"),
	Task.any(
		Task.from_method_name(self, &"load_data"),
		Task.http_get("https://example.com/data.json")),
])
```

<a id="documentation-map"></a>

## 文档导航

| 文档 | 何时阅读 |
| --- | --- |
| [概念](concepts.md) | 了解状态、取消、INIT 值和监控 |
| [Task 参考](reference-task.md) | 查阅 `Task` 方法、其结果及用例 |
| [Cancel 参考](reference-cancel.md) | 查阅 `Cancel` 来源或取消惯用法 |
| [自定义任务与取消](reference-custom.md) | 实现自己的 `Task` 或 `Cancel` |
| [示例配方](recipes.md) | 为具体场景复制模式 |

<a id="requirements-and-installation"></a>

## 要求与安装

* Godot **4.8** 或更高版本。
* 将 `addons/godot-task` 复制到你的项目中。
* 在 **项目 > 项目设置 > 插件** 中启用 **Godot Task**。
* 插件会自动添加 `_TaskAutoload` 单例。

<a id="what-the-add-on-gives-you"></a>

## 该插件提供什么

* `Task`：一个由未来确定的值，具有 **pending**、**completed** 和 **canceled** 状态。
* `Cancel`：单向取消请求，可组合、可定时，并可按信号参数过滤。
* `CustomTask` / `CustomCancel`：用于外部事件的扩展点。
* `MonitoredCustomTask` / `MonitoredCustomCancel`：用于报告死锁的自定义实现的任务和取消基类。
* 组合器：`all`、`all_settled`、`any`、`race`、`count`、`index`。
* 标准来源：方法、绑定方法、信号、过滤后的信号、延迟、帧边界、资源加载和 HTTP 请求。

<a id="five-minute-tour"></a>

## 五分钟快速导览

<a id="await-a-value"></a>

### 等待一个值

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### 等待信号

结果是包含信号参数的 `Array`。

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### 等待方法或协程

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### 取消等待

传入 `Cancel` 会取消等待，**并且**取消任务本身。

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### 组合任务

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## 项目设置

该插件在 **项目 > 项目设置** 下定义了以下设置：

| 设置 | 默认值 | 用途 |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | 启用死锁监控。 |
| `godot_task/monitor/max_recursion` | `3` | 检测到死锁后最多进行的后续巡查次数。`0` 表示禁用后续巡查。 |
| `godot_task/monitor/confirm_frames` | `2` | 在任务/取消被判定结束之前所需的连续 `true` 结果次数。 |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | 退出时取消剩余的受监控对象。 |
| `godot_task/debug/suppress_error_message` | `false` | 抑制插件错误消息。 |
| `godot_task/debug/enable_strict_method_validation` | `false` | 创建任务时验证方法签名。 |
| `godot_task/debug/enable_strict_signal_validation` | `false` | 创建取消/任务时验证信号过滤器。 |

<a id="license"></a>

## 许可证

MIT。参见 [LICENSE](../../LICENSE)。
