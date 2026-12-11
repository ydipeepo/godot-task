[Back to documentation index](index.md)

# Task reference

`Task` is an `Awaitable` that represents a future-determined value with a
cooperative cancellation source. See [Concepts](concepts.md) for the state model.

```gdscript
var result: Variant = await task.wait(cancel)
```

After `wait()` returns, the task is always completed or canceled. A completed
task returns its result; a canceled task returns `null`.

## Constants

| Constant | Purpose |
| --- | --- |
| `Task.STATE_PENDING` | Pending, no waiters. |
| `Task.STATE_PENDING_WITH_WAITERS` | Pending, at least one waiter. |
| `Task.STATE_COMPLETED` | Completed; result available. |
| `Task.STATE_CANCELED` | Canceled; no result. |
| `Task.SKIP` | Wildcard for filtered signal arguments. |

## Method index

| Method | Returns | Typical use case |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Wrap a known value. |
| [canceled](#taskcanceled) | `Task` | Represent failure or an immediate cancellation. |
| [never](#tasknever) | `Task` | Keep a branch pending until a cancel arrives. |
| [with_operators](#taskwith_operators) | `Array` | Bridge callback/manual completion. |
| [from_method_name](#taskfrom_method_name) | `Task` | Await a method or coroutine by name. |
| [from_method](#taskfrom_method) | `Task` | Await a `Callable` or lambda. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Await a named method with fixed arguments. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Same, with arguments in an array. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Await a callable with fixed arguments. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Same, with arguments in an array. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Await a named signal. |
| [from_signal](#taskfrom_signal) | `Task` | Await a `Signal` value. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Await a matching signal emission. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Same, with filter in an array. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Await a matching `Signal`. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Same, with filter in an array. |
| [from](#taskfrom) | `Task` | Normalize a dynamic INIT value. |
| [from_v](#taskfrom_v) | `Task` | Same, with the INIT in an array. |
| [then_method_name](#taskthen_method_name) | `Task` | Continue with a named method. |
| [then_method](#taskthen_method) | `Task` | Continue with a callable. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Continue with a bound named method. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Same, with arguments in an array. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Continue with a bound callable. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Same, with arguments in an array. |
| [then](#taskthen) | `Task` | Normalize a dynamic continuation. |
| [then_v](#taskthen_v) | `Task` | Same, with the continuation in an array. |
| [all](#taskall) | `Task` | Wait for all results. |
| [all_v](#taskall_v) | `Task` | Same, with an array. |
| [all_settled](#taskall_settled) | `Task` | Wait for all outcomes. |
| [all_settled_v](#taskall_settled_v) | `Task` | Same, with an array. |
| [any](#taskany) | `Task` | Wait for the first completed result. |
| [any_v](#taskany_v) | `Task` | Same, with an array. |
| [race](#taskrace) | `Task` | Wait for the first settled task. |
| [race_v](#taskrace_v) | `Task` | Same, with an array. |
| [count](#taskcount) | `Task` | Count completed inputs. |
| [count_v](#taskcount_v) | `Task` | Same, with an array. |
| [index](#taskindex) | `Task` | Index of the first completed input. |
| [index_v](#taskindex_v) | `Task` | Same, with an array. |
| [delay](#taskdelay) | `Task` | Sleep for a number of seconds. |
| [defer](#taskdefer) | `Task` | Resume at the end of the deferred queue. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Resume at the start of the next idle frame. |
| [defer_idle](#taskdefer_idle) | `Task` | Resume at the end of the next idle frame. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Resume at the start of the next physics frame. |
| [defer_physics](#taskdefer_physics) | `Task` | Resume at the end of the next physics frame. |
| [unwrap](#taskunwrap) | `Task` | Flatten nested awaitable results. |
| [load](#taskload) | `Task` | Load a resource on a worker thread. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | Await `all_v` in one call. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | Await `all_settled_v` in one call. |
| [wait_any_v](#taskwait_any_v) | `Variant` | Await `any_v` in one call. |
| [wait_race_v](#taskwait_race_v) | `Variant` | Await `race_v` in one call. |
| [wait_count_v](#taskwait_count_v) | `Variant` | Await `count_v` in one call. |
| [wait_index_v](#taskwait_index_v) | `Variant` | Await `index_v` in one call. |
| [wait_delay](#taskwait_delay) | `Variant` | Await `delay` in one call. |
| [wait_defer](#taskwait_defer) | `Variant` | Await `defer` in one call. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | Await `defer_idle_frame` in one call. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | Await `defer_idle` in one call. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | Await `defer_physics_frame` in one call. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | Await `defer_physics` in one call. |
| [wait](#taskwait) | `Variant` | Await this task. |
| [is_pending](#taskis_pending) | `bool` | Test the pending state. |
| [is_completed](#taskis_completed) | `bool` | Test the completed state. |
| [is_canceled](#taskis_canceled) | `bool` | Test the canceled state. |
| [get_state](#taskget_state) | `int` | Read the exact state constant. |
| [get_name](#taskget_name) | `StringName` | Read the debug name. |

## Creation

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Creates an already-completed task.

**Use cases**

* Return a synchronous value from a function that otherwise returns `Task`.
* Seed a `then` chain.
* Provide a default or fallback value.
* Write tests that do not need to wait.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Creates an already-canceled task. `wait()` returns `null`.

**Use cases**

* Represent a failed validation or unavailable operation.
* Short-circuit a chain.
* Test cancellation paths.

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

Creates a task that never completes by itself.

**Use cases**

* Keep a branch pending until another source cancels it.
* Test timeout and cancellation behavior.
* Hold a placeholder slot in a composition.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Returns `[task, complete: Callable, cancel: Callable]`.

**Use cases**

* Wrap an API that reports completion through a callback.
* Let an editor tool complete a task manually.
* Build a custom event bridge without a class.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Call exactly one of `complete` / `cancel`, once.

## Methods and callables

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Calls the named method and uses its return value as the result. A method with one
extra `Callable` argument receives the task's cancellation callable.

**Use cases**

* Wrap an existing coroutine such as `load_level()`.
* Follow the common convention of a `wait()` method (the default name).
* Convert a long-running method into a composable value.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Calls a `Callable` directly.

**Use cases**

* Use an inline lambda.
* Wrap a callable stored in a variable.
* Avoid keeping an object reference when the callable already carries one.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Calls a named method with prepended arguments.

**Use cases**

* Reuse a parameterized method.
* Partial application (`load("a")`, `load("b")`).
* Keep the call site short in a composition.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Non-vararg variant for an argument array. Use it when arguments are built
dynamically.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Calls a callable with prepended arguments.

**Use cases**

* Bind the receiver and arguments to a lambda.
* Turn a general callable into a no-argument operation.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Non-vararg variant for an argument array.

## Signals

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Waits for the next emission of the named signal. The result is an `Array` of the
signal arguments.

**Use cases**

* Await a one-shot notification.
* Await a UI/animation/audio completion signal.
* Follow a `completed` signal convention (the default name).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Waits for a `Signal` value.

**Use cases**

* The caller already has a signal object.
* Pass a signal through a generic API.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Waits for a signal emission whose arguments match the filter.

**Use cases**

* Wait for a specific entity id.
* Wait for a particular state transition.
* Ignore unrelated emissions.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Non-vararg variant for a filter array.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Filtered variant that takes a `Signal` value.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Non-vararg variant for a filter array.

## Normalization

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Normalizes a dynamic INIT value into a task. See the
[INIT table](concepts.md#init-normalization).

**Use cases**

* Build a generic API that accepts a value, callable, signal or task.
* Deserialize configuration into a task source.
* Support plugin-provided task descriptions.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

Non-vararg variant of `from`.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

## Continuations

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Runs a named method after this task completes.

**Use cases**

* Sequential pipeline: load → parse → apply.
* Post-process a result without nesting awaits.
* Keep each step as a named method.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

If this task is canceled, the continuation is not called and the returned task is
canceled.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Runs a callable after this task completes.

**Use cases**

* Inline transformation.
* Convert a result into another shape.
* Start a coroutine that needs the previous result.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Runs a named method with prepended arguments after completion.

**Use cases**

* Reuse a parameterized post-processing method.
* Pass configuration to the next step.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Non-vararg variant for an argument array.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Runs a callable with prepended arguments after completion.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Non-vararg variant for an argument array.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normalizes a dynamic continuation. It accepts a value, task, object with a
`wait()` method, callable or composite description.

**Use cases**

* Build pipelines from data.
* Continue with a plain value when no work is needed.
* Dispatch to the appropriate `then_*` variant.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

Non-vararg variant of `then`.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

## Combinators

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Waits for all inputs to complete. Result: `Array` of results in input order.
Cancels when any input cancels. Empty input completes with `[]`.

**Use cases**

* Run independent work in parallel.
* Load several resources before entering a scene.
* Gather results from multiple services.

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

Non-vararg variant of `all`.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Waits for all inputs to settle, whether completed or canceled. Result: `Array` of
`Task` objects. Never cancels because of an input.

**Use cases**

* Run all cleanup or validation steps even if some fail.
* Report per-item success/failure.
* Inspect failures without aborting the batch.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Non-vararg variant of `all_settled`.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Completes with the first **completed** input's result. Cancels when all inputs
cancel. Empty input cancels.

**Use cases**

* Take the fastest successful response.
* Try several mirrors or caches.
* Wait for one of several alternative signals.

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

Non-vararg variant of `any`.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Completes when the first input **settles**, even if that input was canceled. The
result is the settled input as a `Task`. Empty input stays pending forever.

**Use cases**

* Detect which operation finished first, including failure.
* Implement a first-to-finish pattern where failure is also information.
* Combine with `Cancel.timeout` when a pending empty race must be bounded.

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

Non-vararg variant of `race`.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Waits for all inputs to settle and returns the number of completed inputs.

**Use cases**

* Report how many of N operations succeeded.
* Score partial success.
* Aggregate batch results without keeping each task.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

Non-vararg variant of `count`.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Completes with the zero-based index of the first completed input. Cancels if all
inputs cancel. Empty input cancels.

**Use cases**

* Know which alternative succeeded.
* Select a matching resource or endpoint by position.
* Diagnose which signal fired first.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Non-vararg variant of `index`.

## Timing

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Waits for `timeout` seconds. The result is `timeout`. Negative timeouts cancel;
zero completes immediately with `0.0`.

**Use cases**

* Pacing: cooldowns, animation delays, retry backoff.
* Provide a fallback after a timeout with `Task.any`.
* Cancel the waited task itself with `Cancel.timeout`.
* Delay before continuing a pipeline.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Completes at the end of the current deferred call queue. Result: `null`.

**Use cases**

* Let the current signal/callback finish before continuing.
* Avoid re-entering a container while it is being modified.
* Break a long synchronous loop into turns.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Completes at the start of the next idle frame. Result: process delta.

**Use cases**

* Wait for one rendered frame.
* Synchronize with `_process`-driven visuals.
* Timing measurements in tests.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Completes at the end of the next idle frame. Result: process delta.

**Use cases**

* Wait until all idle processing for the frame has run.
* Defer work until layout/animation updates settle.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Completes at the start of the next physics frame. Result: physics delta.

**Use cases**

* Synchronize with physics processing.
* Measure physics-frame timing.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Completes at the end of the next physics frame. Result: physics delta.

**Use cases**

* Wait for physics resolution before continuing.
* Defer changes until after physics callbacks.

## Results

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Unwraps nested `Awaitable` results. `0` wraps the current task without
unwrapping; a negative depth cancels.

**Use cases**

* A method returns a `Task` and the caller wants its value.
* Flatten nested compositions.
* Normalize a heterogeneous API.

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

Loads a resource on a worker thread. Completes with the resource or cancels on
error.

**Use cases**

* Load scenes/resources without blocking the main thread.
* Load several resources in parallel with `all`.
* Preload assets before a transition.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

The HTTP factories share the same result format:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

A negative timeout cancels; `0` means no timeout. Error status codes such as
`404` still complete with a response; only request failures and timeouts cancel.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Use cases:** fetch JSON/API data, poll an endpoint, download a file.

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

**Use cases:** check whether a resource exists, read headers without downloading
the body.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Use cases:** submit a form, create a resource, send JSON (`body` as a string).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Use cases:** replace a resource, upload a full document.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Use cases:** remove a resource, send a body with the deletion request.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Use cases:** discover allowed methods (CORS-style preflight), inspect API
capabilities.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Use cases:** partially update a resource, send a minimal change document.

## Wait helpers

These create a task and await it in one call. Each accepts an optional
`cancel: Cancel` last argument. Use them when you do not need to inspect the task
afterwards; create the task explicitly when you need `is_completed()` /
`is_canceled()`.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Awaits `all_v`. Returns the result array or `null` if canceled.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Awaits `all_settled_v`. Returns an array of tasks or `null` if canceled.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Awaits `any_v`. Returns the first completed result or `null` if canceled.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Awaits `race_v`. Returns the first settled task or `null` if the outer wait is
canceled.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Awaits `count_v`. Returns the completed count or `null` if canceled.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Awaits `index_v`. Returns the first completed index or `null` if canceled.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Awaits `delay`. Returns the delay value or `null` if canceled.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Awaits `defer`. Returns `null` whether it completed or was canceled; use
`Task.defer()` directly if you need to distinguish.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Awaits `defer_idle_frame`. Returns the process delta or `null` if canceled.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Awaits `defer_idle`. Returns the process delta or `null` if canceled.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Awaits `defer_physics_frame`. Returns the physics delta or `null` if canceled.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Awaits `defer_physics`. Returns the physics delta or `null` if canceled.

## Inspection

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Waits until the task settles. Returns the result or `null` if canceled.

**Use cases**

* Read a signal/method result.
* Join a composition.
* Apply a timeout or external cancellation.

Must be used with `await`. If the task is already settled, it returns
immediately.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true` while neither completed nor canceled.

**Use cases**

* Avoid starting duplicate work.
* Decide whether a task still needs a cancel source.
* Assert initial state in tests.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true` when a result is available.

**Use cases**

* Distinguish a completed `null` result from cancellation.
* Check a task after awakening.
* Validate a batch result.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true` when the task was canceled.

**Use cases**

* Report timeout/failure.
* Branch cleanup logic.
* Assert cancellation in tests.

### Task.get_state

```gdscript
func get_state() -> int
```

Returns one of the `Task.STATE_*` constants.

**Use cases**

* Logging and diagnostics.
* Distinguishing both pending states.
* Protocol code that serializes state.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Returns a debug name such as `&"Task.delay"`. The name is not unique.

**Use cases**

* Log messages.
* Debugger labels.
* Test assertions.
