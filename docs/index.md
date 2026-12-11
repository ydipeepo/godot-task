[Back to README](../README.en.md)

# Godot Task documentation

Godot Task is a GDScript add-on that provides a single awaitable abstraction for
signals, coroutines, timers, resource loads and HTTP requests. It is designed for
pseudo-asynchronous code where callbacks would otherwise be nested.

```gdscript
var result: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_signal_name(self, &"completed"),
	Task.any(
		Task.from_method_name(self, &"load_data"),
		Task.http_get("https://example.com/data.json")),
])
```

## Documentation map

| Document | Read it when you need to... |
| --- | --- |
| [Concepts](concepts.md) | Understand states, cancellation, INIT values and monitoring |
| [Task reference](reference-task.md) | Look up a `Task` method, its result and use cases |
| [Cancel reference](reference-cancel.md) | Look up a `Cancel` source or cancellation idiom |
| [Custom tasks and cancels](reference-custom.md) | Implement your own `Task` or `Cancel` |
| [Recipes](recipes.md) | Copy a pattern for a concrete situation |

## Requirements and installation

* Godot **4.8** or later.
* Copy `addons/godot-task` into your project.
* Enable **Godot Task** in **Project > Project Settings > Plugins**.
* The plugin adds the `_TaskAutoload` singleton automatically.

## What the add-on gives you

* `Task`: a future-determined value with **pending**, **completed** and
  **canceled** states.
* `Cancel`: a one-way cancellation request that can be composed, timed and
  filtered by signal arguments.
* `CustomTask` / `CustomCancel`: extension points for external events.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: task and cancel bases for
  custom implementations that report deadlocks.
* Combinators: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Standard sources: methods, bound methods, signals, filtered signals, delays,
  frame boundaries, resource loads and HTTP requests.

## Five-minute tour

### Await a value

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

### Await a signal

The result is an `Array` containing the signal arguments.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

### Await a method or coroutine

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

### Cancel a wait

Passing a `Cancel` cancels the wait **and** the task itself.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

### Compose tasks

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

## Project settings

The plugin defines these settings under **Project > Project Settings**:

| Setting | Default | Purpose |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Enable deadlock monitoring. |
| `godot_task/monitor/max_recursion` | `3` | Maximum follow-up patrols after a deadlock is detected. `0` disables follow-ups. |
| `godot_task/monitor/confirm_frames` | `2` | Consecutive `true` results required before a task/cancel is settled. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Cancel remaining monitored objects on exit. |
| `godot_task/debug/suppress_error_message` | `false` | Suppress add-on error messages. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Validate method signatures when a task is created. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Validate signal filters when a cancel/task is created. |

## License

MIT. See [LICENSE](../LICENSE).
