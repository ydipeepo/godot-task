[Back to documentation index](index.md)

# Custom tasks and cancels

The built-in factories cover most cases. When an external event or resource
needs its own type, derive from these classes.

| Base | Use it when |
| --- | --- |
| `CustomTask` | You need a custom `Task` implementation. |
| `CustomCancel` | You need a custom cancellation source. |
| `MonitoredCustomTask` | A custom task can deadlock and should be detected. |
| `MonitoredCustomCancel` | A custom cancel can get stuck and should be detected. |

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

`CustomTask` implements the `Task` bookkeeping. You provide:

* a debug name passed to the constructor;
* the event that calls `release_complete(result)` or `release_cancel()`;
* `finalize()` cleanup.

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

### Rules

* Call `release_complete` or `release_cancel` **exactly once**.
* `finalize()` is called exactly once after the task settles. Do not call it
  yourself.
* Disconnect signals and release resources in `finalize()`.
* A `CustomTask` starts pending. It does not complete until you release it.
* If you await another `CustomTask`, use `temporary_wait` / `temporary_release`.
* If you await a plain `Task`, pass `get_cascade_cancel()` as the cancel.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Returns the name passed to `super(name)`. Implements `Task.get_name`.

**Use cases:** logs, debugger labels, test assertions.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Returns the state maintained by `CustomTask`.

**Use cases:** diagnostics and logging that need the exact state.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Returns a shared cancel that is requested when this task settles, either by
completion or cancellation.
If the task has already settled, the returned cancel is already requested.

**Use cases**

* Pass it to a child `Task.wait(cancel)` so the child stops when the parent
  settles.
* Prevent orphaned waits in combinators and custom tasks.
* Stop background work when only the parent result is still needed.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Do not request the returned cancel manually.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Waits until `release_complete` or `release_cancel` is called. A cancel request
cancels this task through `release_cancel`.

**Use cases:** callers await a custom task exactly like a built-in task.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Stores the result, transitions to completed, and wakes waiters.

**Use cases**

* Complete when an external operation succeeds.
* Publish the final value of a manual pipeline.
* Return a value from a custom event bridge.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Transitions to canceled and wakes waiters. `wait()` returns `null`.

**Use cases**

* Fail an external operation.
* Abort when a required object disappears.
* Implement a custom timeout or validation failure.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Waits for another `CustomTask` without registering the caller's cancel on it.
Pass `self` as `object`.

**Use cases**

* Compose custom tasks without disturbing the inner task's waiters.
* Wait for a shared task from multiple custom tasks.
* Release a specific waiter with `temporary_release`.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Every call must be paired with `temporary_release`, normally in `finalize()`.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Releases the wait created by `temporary_wait(object)`. A release that happens
before `temporary_wait` is remembered, so the wait returns immediately.

**Use cases**

* Cancel a dependency without canceling the inner task.
* Clean up in `finalize()`.
* Let a task settle while its dependents are being discarded.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Cleanup hook called exactly once when the task settles.

**Use cases**

* Disconnect signals.
* Free worker nodes/timers.
* Release `temporary_wait` references.

Do not call it directly.

### Complete example: signal-backed custom task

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

### Complete example: composing custom tasks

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

`CustomCancel` implements the `Cancel` bookkeeping. You provide:

* a debug name passed to the constructor;
* the event that calls `request()`;
* `finalize()` cleanup.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

### Rules

* Call `request()` when the event happens. Later calls are ignored.
* `requested` is emitted once.
* `finalize()` is called exactly once after the request. Do not call it
  yourself.
* Disconnect signals and release resources in `finalize()`.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Returns whether cancellation has been requested.

**Use cases:** avoid starting new work after cancellation, assert state in tests,
guard cleanup.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Returns the name passed to `super(name)`.

**Use cases:** logs, debugger labels, test assertions.

### CustomCancel.request

```gdscript
func request() -> void
```

Requests cancellation, emits `requested`, and calls `finalize()` once.

**Use cases**

* A button or input action requests cancellation.
* A lifetime object is freed.
* A custom protocol receives an abort message.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Cleanup hook called exactly once after the request.

**Use cases**

* Disconnect the source signal.
* Free a timer or worker.
* Clear references.

Do not call it directly.

### Complete example: custom cancel from a method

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

`MonitoredCustomTask` is a `CustomTask` that reports deadlocks to the add-on
monitor. Use it when a bug could leave the task pending forever.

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

Called periodically while the task is pending. Return `true` only when no future
event can settle it. The monitor calls `release_cancel()` after
`is_indefinitely_pending()` has returned `true` on
`godot_task/monitor/confirm_frames` consecutive checks (default `2`).

**Use cases**

* Detect a freed signal owner.
* Detect a lost worker/connection.
* Detect an impossible state in a state machine.

Do not use it as normal timeout logic; use `Cancel.timeout` for that.

## MonitoredCustomCancel

`MonitoredCustomCancel` is a `CustomCancel` that reports deadlocks. Return
`true` from `is_indefinitely_pending()` when the cancel source can no longer
fire. The monitor calls `request()` after the configured number of consecutive
`true` results (`godot_task/monitor/confirm_frames`, default `2`).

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

## Checklist for custom implementations

1. Call `super(name)` in `_init`.
2. Complete or cancel exactly once.
3. Implement `finalize()`.
4. Disconnect signals you connected.
5. Use `get_cascade_cancel()` for plain `Task` children.
6. Use `temporary_wait` / `temporary_release` for `CustomTask` children.
7. Derive from the monitored variant if waiting forever is possible, and keep
   `is_indefinitely_pending()` true for consecutive checks.
8. Add tests for complete, cancel and cleanup paths.
