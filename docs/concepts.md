[Back to documentation index](index.md)

# Concepts

This page explains the model behind the API. For per-method details see
[Task reference](reference-task.md) and [Cancel reference](reference-cancel.md).

## Awaitable

`Awaitable` is the minimal interface:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` must be called with `await`. It returns:

* the result when the operation **completed**;
* `null` when the operation was **canceled**.

`Task` is the main implementation. Do not implement `Awaitable` directly; derive
from [CustomTask](reference-custom.md) instead.

## Task lifecycle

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

A `Task` is always in exactly one state:

| Constant | Value | Meaning | Terminal |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | No result yet, no caller is waiting. | No |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | No result yet, at least one caller is in `wait()`. | No |
| `Task.STATE_COMPLETED` | 2 | The result is available. | Yes |
| `Task.STATE_CANCELED` | 3 | There is no result. | Yes |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Once completed or canceled, a task never changes again. After
`await task.wait(...)`, the task is always either completed or canceled.

### Reading the result

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

A completed task may legitimately return `null`. When `null` is a valid result,
always check `is_completed()` / `is_canceled()` after awaiting. The same applies
to `all_settled()`, which returns an array of `Task` objects rather than raw
values.

### Inspection

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Use `is_pending()` instead of comparing against both pending constants manually.

## Cancellation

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

`Cancel` is a one-way request:

```text
pending -> requested (terminal)
```

It is cooperative. A task observes the cancel passed to `wait()`:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

When the cancel requests cancellation while the task is pending:

1. `wait()` returns `null`.
2. The task state becomes `STATE_CANCELED`.
3. Any resources owned by the task are finalized.

If the task is already completed, passing an already-requested cancel does not
discard the result; `wait()` returns the stored result immediately.

### Cancellation is part of the task, not only the wait

Canceling a wait cancels the task. This is intentional: a canceled `Task` is a
settled value that other tasks can observe. It also means a task should not be
reused after its wait was canceled.

### Combining cancellation sources

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

An empty `Cancel.merged()` is already requested. `Cancel.merged(a, b)` is
requested as soon as any input is requested.

### Propagating cancellation through a chain

When a task awaits another task and should stop the child when the parent
settles, use `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

The returned cancel is requested when the parent completes **or** cancels. This
prevents orphaned child waits when only one branch of a composition is needed.

For a custom task that waits on another `CustomTask`, use
`temporary_wait(self)` / `temporary_release(self)` instead of `wait()`. See
[Custom tasks and cancels](reference-custom.md).

## Task sources

### Completed, canceled and never

| Factory | State | Result |
| --- | --- | --- |
| `Task.completed(value)` | Completed | `value` |
| `Task.canceled()` | Canceled | `null` |
| `Task.never()` | Pending | Never completes without a `Cancel` |
| `Task.with_operators()` | Pending | Settled by the returned callables |

`Task.with_operators()` returns `[task, complete, cancel]`. Call exactly one of
`complete` or `cancel`, and call it once.

### Methods and coroutines

`Task.from_method` / `from_method_name` call the method and use its return value
as the result. A method may be a coroutine (use `await` inside it).

If the method accepts one extra `Callable` as its last argument, the task passes
its cancellation callable:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Bound variants prepend the supplied arguments:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

### Signals

A signal-backed task completes on the next emission. Its result is an `Array`
of the signal arguments:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Filtered variants wait for a matching emission:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* The filter size must match the signal argument count.
* `Task.SKIP` / `Cancel.SKIP` matches any value for that argument.
* Without filters, the first emission wins.

### Delay and frame boundaries

| Factory | Completes at | Result |
| --- | --- | --- |
| `Task.delay(t)` | After `t` seconds | `t` |
| `Task.defer()` | End of the current deferred queue | `null` |
| `Task.defer_idle_frame()` | Start of the next idle frame | process delta |
| `Task.defer_idle()` | End of the next idle frame | process delta |
| `Task.defer_physics_frame()` | Start of the next physics frame | physics delta |
| `Task.defer_physics()` | End of the next physics frame | physics delta |

`Task.delay` with a negative timeout returns a canceled task; zero completes
immediately with `0.0`. `ignore_pause` and `ignore_time_scale` are forwarded to
the underlying `SceneTreeTimer`.

### Resource loads and HTTP

`Task.load` uses a worker thread and completes with the loaded resource.
`Task.http_*` uses `HTTPRequest` and completes with a result dictionary:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Both cancel on failure. HTTP error status codes such as `404` still complete
with a response body; only request failures and timeouts cancel the task.

## Composition semantics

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

Completes when **all** inputs complete. The result is an `Array` in input order.
Cancels when any input cancels. Empty input completes with `[]`.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Completes when **all** inputs are settled, whether completed or canceled. The
result is an `Array` of `Task` objects. Empty input completes with `[]`.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Completes with the result of the **first completed** input. Cancels when all
inputs cancel. Empty input cancels immediately.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Completes when **any** input settles, including a canceled input. The result is
the settled input as a `Task`, not its raw value. Empty input stays pending
forever.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Difference from `any`: `any` waits for a **completed** value and ignores
canceled inputs until all cancel; `race` accepts the first **settled** input,
even a canceled one.

### count and index

`count` completes with the number of completed inputs after all inputs settle.
`index` completes with the zero-based index of the first completed input and
cancels if all inputs cancel.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

### Empty input summary

| Factory | Empty input behavior |
| --- | --- |
| `all` | completes with `[]` |
| `all_settled` | completes with `[]` |
| `any` | canceled |
| `race` | pending forever |
| `count` | completes with `0` |
| `index` | canceled |
| `Cancel.merged` | requested immediately |

## INIT normalization

`Task.from(...)` normalizes its arguments with this priority. Lower rows have
lower priority.

| INIT | Dispatch |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name` if the method exists, otherwise `from_filtered_signal_name` if the signal exists |
| `Object, String` | `from_method_name` if the method exists, otherwise `from_signal_name` if the signal exists |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | wraps the task; an already-canceled task becomes canceled |
| `Object` | `from_method_name(object, &"wait")` if it has `wait()`, otherwise `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Plain value | `completed(value)` |

`Task.then(...)` uses the same idea but dispatches to the corresponding
`then_*` methods.

`Cancel.from(...)` has its own normalization:

| INIT | Dispatch |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | wraps it; an already-requested cancel becomes requested |
| `Object` | `from_signal_name(object, &"completed")` |
| Empty | `canceled()` |
| Anything else | requested cancel (and an error message) |

## Monitoring and deadlocks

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

Custom tasks and cancels that can wait forever should derive from
`MonitoredCustomTask` / `MonitoredCustomCancel` and implement
`is_indefinitely_pending()`.

The add-on checks pending monitored objects once per frame. A deadlock is
confirmed only after `is_indefinitely_pending()` returns `true` on
`godot_task/monitor/confirm_frames` consecutive checks (default `2`). When
confirmed:

* a monitored task is canceled via `release_cancel()`;
* a monitored cancel is requested via `request()`.

After a detection, the monitor can run up to
`godot_task/monitor/max_recursion` follow-up patrols in the same frame to settle
tasks that depend on the deadlocked one.

Monitoring is controlled by `godot_task/monitor/*` project settings. It is a
safety net for bugs, not a normal control-flow mechanism.

## Errors and debug settings

Factory methods validate their inputs. On error they print an add-on message
(unless `godot_task/debug/suppress_error_message` is enabled) and return a
canceled task/cancel instead of throwing.

Strict method and signal validation can reject signatures early:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

## Internal classes

Classes and files whose names start with an underscore (for example
`_Autoload.gd`, `_Completed.gd`, `_From*.gd`) are implementation details.
Use the public factories and extension bases instead.
