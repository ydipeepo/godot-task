[Back to documentation index](index.md)

# Cancel reference

`Cancel` is a one-way cancellation request. It starts pending, becomes requested
once, and never returns to pending.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

See [Concepts](concepts.md#cancellation) for cancellation semantics.

## Members

### Cancel.SKIP

Wildcard value for filtered signal arguments.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Emitted exactly once when cancellation is requested. Prefer
`is_requested()` when the request may already have happened.

**Use cases**

* Run cleanup immediately when a cancel source fires.
* Update UI (enable/disable a button).
* Bridge a `Cancel` into another system.

## Method index

| Method | Returns | Typical use case |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | A source that is already requested. |
| [with_operators](#cancelwith_operators) | `Array` | Manual/external cancellation. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Cancel when a named signal fires. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Cancel when a `Signal` fires. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Cancel on a matching emission. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Same, with filter in an array. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Filtered variant for a `Signal`. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Same, with filter in an array. |
| [from](#cancelfrom) | `Cancel` | Normalize a dynamic INIT value. |
| [from_v](#cancelfrom_v) | `Cancel` | Same, with the INIT array. |
| [timeout](#canceltimeout) | `Cancel` | Deadline. |
| [deferred](#canceldeferred) | `Cancel` | Cancel at the end of the current frame. |
| [merged](#cancelmerged) | `Cancel` | Combine cancellation sources. |
| [merged_v](#cancelmerged_v) | `Cancel` | Same, with an array. |
| [is_requested](#cancelis_requested) | `bool` | Read the cancellation state. |
| [get_name](#cancelget_name) | `StringName` | Debug name. |

## Creation

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Creates an already-requested cancel.

**Use cases**

* Represent an immediate abort.
* Short-circuit a method that returns a `Cancel`.
* Test cancellation paths.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Returns `[cancel, request: Callable]`.

**Use cases**

* Bridge a non-signal event (a method call, a UI action).
* Let an editor tool request cancellation manually.
* Build a custom cancel without a class.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Call `request` once. Later calls are ignored.

## Signal sources

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Requests cancellation when the named signal fires.

**Use cases**

* Cancel a task when a node exits the tree or a dialog closes.
* Use an existing `completed` signal (the default name).
* Tie a long-running wait to a lifetime signal.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Requests cancellation when the `Signal` fires.

**Use cases**

* The caller already has a signal object.
* Forward a signal through a generic API.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Requests cancellation on a matching signal emission.

**Use cases**

* Cancel only when a specific item is removed.
* Ignore unrelated state changes.
* Filter by id and use `Cancel.SKIP` for the rest.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Non-vararg variant for a filter array.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Filtered variant that takes a `Signal` value.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Non-vararg variant for a filter array.

## Normalization

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Normalizes a dynamic INIT value into a cancel. See the
[Cancel INIT table](concepts.md#init-normalization).

**Use cases**

* Build a generic cancellation API.
* Accept a signal, an object, a cancel or a task description.
* Support plugin-provided cancellation sources.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Non-vararg variant. Pass the argument array that `from` would have received:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

## Timing and composition

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Requests cancellation after `timeout_` seconds. A value of `0` or less requests
immediately.

**Use cases**

* Bound a network request or a long wait.
* Implement a retry deadline.
* Guard against a stuck custom task.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Requests cancellation at the end of the current frame.

**Use cases**

* Cancel after the current callback finishes.
* Avoid canceling while a container is being modified.
* Test "cancel after one turn" behavior.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Requests when any input requests. An empty `merged()` is already requested.

**Use cases**

* Combine a timeout, a UI cancel button and a lifetime signal.
* Let several systems stop the same task.
* Centralize cancellation sources for a screen.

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

Non-vararg variant for an array of INIT values.

## Inspection

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true` once cancellation has been requested. Never returns to `false`.

**Use cases**

* Check whether cleanup already ran.
* Avoid scheduling more work after cancellation.
* Assert state in tests.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Returns a debug name such as `&"Cancel.timeout"`. The name is not unique.

**Use cases**

* Logging.
* Debugger labels.
* Test assertions.
