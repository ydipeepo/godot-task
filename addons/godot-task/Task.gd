## Represents a future-determined value produced by an asynchronous operation.
##
## A [Task] is a proxy for a value that may not be known when it is created. It
## links the completion of a signal or coroutine to either a result or a
## cancellation, so signals and coroutines can return a value like synchronous
## methods do without blocking the caller.
##
## [b]Lifecycle[/b]
## A [Task] is always in exactly one of these states:
## [codeblock]
## STATE_PENDING
##   -> STATE_PENDING_WITH_WAITERS   (at least one caller is awaiting wait())
##   -> STATE_COMPLETED              (terminal, result available)
##   -> STATE_CANCELED               (terminal, no result)
## [/codeblock]
## Once a [Task] reaches [constant STATE_COMPLETED] or [constant STATE_CANCELED],
## it never changes state again.
##
## [b]Reading the result[/b]
## [codeblock]
## var task := Task.delay(0.5)
## var result: Variant = await task.wait()
## if task.is_completed():
##     print(result) # 0.5
## elif task.is_canceled():
##     print("canceled")
## [/codeblock]
## [method wait] returns the result when the task completed and [code]null[/code]
## when it was canceled. Check [method is_completed] / [method is_canceled] when
## [code]null[/code] is a valid result.
##
## [b]Cancellation[/b]
## Passing a [Cancel] to [method wait] interrupts that wait and also cancels the
## [Task] itself, so the state seen after [method wait] is always completed or
## canceled. Custom tasks can pass [method CustomTask.get_cascade_cancel] to the
## tasks they await to propagate cancellation.
##
## [b]INIT values[/b]
## Many factory methods accept INIT values. An INIT is normalized by [method from]:
## a [Task], [Callable], [Signal], [Object] plus name/arguments, or a plain value.
## Plain values become an already-completed [Task].
##
## [b]AI usage[/b]
## - Always [code]await[/code] [method wait] and check the state afterwards.
## - Prefer the combinator factories ([method all], [method any], [method race],
##   [method all_settled], [method count], [method index]) over manual signal wiring.
## - Use only the documented factory methods. Classes whose names start with an
##   underscore are internal implementation details.

@abstract
class_name Task extends Awaitable

#-------------------------------------------------------------------------------
#	CONSTANTS
#-------------------------------------------------------------------------------

## Initial state: no result yet and no caller blocked in [method wait].
## The state changes when the task settles or when a caller starts waiting.
const STATE_PENDING := 0

## Pending state with at least one caller blocked in [method wait].
## This is an internal distinction; use [method is_pending] to test both pending
## states without caring which one applies.
const STATE_PENDING_WITH_WAITERS := 1

## Completed state. The result is available and the state will never change.
const STATE_COMPLETED := 2

## Canceled state. There is no result and the state will never change.
const STATE_CANCELED := 3

## Wildcard filter value used by [method from_filtered_signal] and
## [method from_filtered_signal_name].[br]
## [br]
## When an element of the filter [Array] is [constant SKIP], that signal argument
## is not compared and matches any value.
const SKIP: Object = preload("uid://d2va1f1opsrlq")

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Creates a [Task] that is already completed with [param result].[br]
## [br]
## [b]Parameters:[/b]
## - [param result]: The value returned by [method wait]. Defaults to [code]null[/code].
## [br]
## [b]Returns:[/b] A task in [constant STATE_COMPLETED].
## [codeblock]
## var t := Task.completed(123)
## var r: Variant = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
static func completed(result: Variant = null) -> Task:
	return preload("uid://cxtfk6753t3x5").create(result)

## Creates a [Task] that is already canceled.[br]
## [br]
## [b]Returns:[/b] A task in [constant STATE_CANCELED]. [method wait] returns
## [code]null[/code].
## [codeblock]
## var t := Task.canceled()
## var r: Variant = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
static func canceled() -> Task:
	return preload("uid://cs53oltrhgj3q").create()

## Creates a [Task] that never completes by itself.[br]
## [br]
## [b]Returns:[/b] A task in [constant STATE_PENDING] that has no result source.
## [codeblock]
## var t := Task.never()
## assert(t.is_pending())
## var r: Variant = await t.wait(Cancel.timeout(1.0))
## assert(t.is_canceled())
## [/codeblock]
## [note]It can only be canceled by passing a [Cancel] to [method wait].[/note]
static func never() -> Task:
	return preload("uid://dnj148hmipgia").create()

## Creates a pending [Task] together with the callables that settle it.[br]
## [br]
## [b]Returns:[/b] [code][Task, complete: Callable, cancel: Callable][/code].
## [codeblock]
## var opers := Task.with_operators()
## var task: Task = opers[0]
## var complete: Callable = opers[1]
## var cancel: Callable = opers[2]
##
## complete.call(123) # task becomes completed with 123
## # or:
## cancel.call()      # task becomes canceled
## [/codeblock]
## [note]Call exactly one of the two callables, and call it only once.[/note]
static func with_operators() -> Array:
	return preload("uid://cgvk8ffourjr8").create()

## Creates a [Task] that invokes the method named [param method_name] on [param object].[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The receiver. It must be valid and must define the method.
## - [param method_name]: The method to call. Defaults to [code]&"wait"[/code].
## [br]
## [b]Returns:[/b] A task that completes with the method's return value, or
## cancels when the method calls its cancellation [Callable].
## [codeblock]
## func f():
##     return 123
##
## var t := Task.from_method_name(self, &"f")
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) as an 1st argument for cancellation:
## [codeblock]
## func f(cancel: Callable):
##     cancel.call()
##     return 123
##
## var t = Task.from_method_name(self, &"f")
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
## [note]This [Task] holds a strong reference to [param object] until it is
## completed or canceled. Use [method from_method] when no object reference is
## needed.[/note]
static func from_method_name(object: Object, method_name := &"wait") -> Task:
	return preload("uid://dy8sicj8lrg8y").create(object, method_name)

## Creates a [Task] that invokes [param method].[br]
## [br]
## [b]Parameters:[/b]
## - [param method]: The [Callable] to invoke. It may be a coroutine.
## [br]
## [b]Returns:[/b] A task that completes with the method's return value, or
## cancels when the method calls its cancellation [Callable].
## [codeblock]
## func f():
##     return 123
##
## var t = Task.from_method(f)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) as an 1st argument for cancellation:
## [codeblock]
## func f(cancel: Callable):
##     cancel.call()
##     return 123
##
## var t = Task.from_method(f)
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
static func from_method(method: Callable) -> Task:
	return preload("uid://dxdjtx2f1e176").create(method)

## Non-vararg variant of [method from_bound_method_name].[br]
## [br]
## Use this form when the arguments are already stored in an [Array]. It is
## otherwise identical to [method from_bound_method_name].
## [note]This [Task] holds a strong reference to [param object] until it is
## completed or canceled.[/note]
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task:
	return preload("uid://0qyj5d0p0hoo").create(object, method_name, bind_args)

## Creates a [Task] that invokes the named method on [param object] with bound arguments.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The receiver. It must be valid and must define the method.
## - [param method_name]: The method to call.
## - [param bind_args]: Arguments prepended to the call. Defaults to none.
## [br]
## [b]Returns:[/b] A task that completes with the method's return value, or
## cancels when the method calls its cancellation [Callable].
## [codeblock]
## func f(a, b):
##     return a + b
##
## var t := Task.from_bound_method_name(self, &"f", 45, 78)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) as an 1st argument for cancellation:
## [codeblock]
## func f(a, b, cancel: Callable):
##     cancel.call()
##     return a + b
##
## var t = Task.from_bound_method_name(self, &"f", 45, 78)
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
## [note]This [Task] holds a strong reference to [param object] until it is
## completed or canceled.[/note]
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task:
	return from_bound_method_name_v(object, method_name, bind_args)

## Non-vararg variant of [method from_bound_method].[br]
## [br]
## Use this form when the bound arguments are already stored in an [Array].
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task:
	return preload("uid://cw5fbusiiwqmv").create(method, bind_args)

## Creates a [Task] that invokes [param method] with bound arguments.[br]
## [br]
## [b]Parameters:[/b]
## - [param method]: The [Callable] to invoke.
## - [param bind_args]: Arguments prepended to the call. Defaults to none.
## [br]
## [b]Returns:[/b] A task that completes with the method's return value, or
## cancels when the method calls its cancellation [Callable].
## [codeblock]
## func f(a, b):
##     return a + b
##
## var t := Task.from_bound_method(f, 45, 78)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) as an 1st argument for cancellation:
## [codeblock]
## func f(a, b, cancel: Callable):
##     cancel.call()
##     return a + b
##
## var t = Task.from_bound_method(f, 45, 78)
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task:
	return from_bound_method_v(method, bind_args)

## Creates a [Task] that completes when the named signal on [param object] is emitted.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The signal owner. It must be valid and must define the signal.
## - [param signal_name]: The signal to observe. Defaults to [code]&"completed"[/code].
## [br]
## [b]Returns:[/b] A task whose result is an [Array] containing the signal arguments.
## [codeblock]
## signal s
##
## var t := Task.from_signal_name(self, &"s")
## s.emit()
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [])
## [/codeblock]
## You can also specify a signal that take arguments:
## [codeblock]
## signal s(a, b)
##
## var t = Task.from_signal_name(self, &"s")
## s.emit(45, 78)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [45, 78])
## [/codeblock]
## The result of this [Task] will be an [Array] containing the signal arguments.[br]
## [br]
## [note]This [Task] holds a strong reference to [param object] until it is
## completed or canceled.[/note]
static func from_signal_name(object: Object, signal_name := &"completed") -> Task:
	return preload("uid://bcixwy06v8s6n").create(object, signal_name)

## Creates a [Task] that completes when [param signal_] is emitted.[br]
## [br]
## [b]Parameters:[/b]
## - [param signal_]: The signal to observe. It must be associated with a live object.
## [br]
## [b]Returns:[/b] A task whose result is an [Array] containing the signal arguments.
## [codeblock]
## signal s
##
## var t := Task.from_signal(s)
## s.emit()
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [])
## [/codeblock]
## You can also specify a signal that take arguments:
## [codeblock]
## signal s(a, b)
##
## var t := Task.from_signal(s)
## s.emit(45, 78)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [45, 78])
## [/codeblock]
## The result of this [Task] will be an [Array] containing the signal arguments.
static func from_signal(signal_: Signal) -> Task:
	return preload("uid://dcuyxx4r6qafe").create(signal_)

## Non-vararg variant of [method from_filtered_signal_name].[br]
## [br]
## Use this form when the filter is already stored in an [Array].
## [note]This [Task] holds a strong reference to [param object] until it is
## completed or canceled.[/note]
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task:
	return preload("uid://bvyq3bu45benl").create(object, signal_name, filter_args)

## Creates a [Task] that completes when the named signal emits matching arguments.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The signal owner. It must be valid and must define the signal.
## - [param signal_name]: The signal to observe.
## - [param filter_args]: Expected argument values. Use [constant SKIP] to ignore
##   an argument. The number of filter values must match the signal argument count.
## [br]
## [b]Returns:[/b] A task whose result is an [Array] containing the signal arguments.
## [codeblock]
## signal s(a, b)
##
## var t := Task.from_filtered_signal_name(self, &"s", 78, true)
## s.emit(45, true)
## s.emit(78, true)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [78, true])
## [/codeblock]
## You can also specify wildcard values ([constant Task.SKIP]) in the filter:
## [codeblock]
## signal s(a, b)
##
## var t := Task.from_filtered_signal_name(self, &"s", Task.SKIP, true)
## s.emit(78, false)
## s.emit(78, true)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [78, true])
## [/codeblock]
## The result of this [Task] will be an [Array] containing the signal arguments.[br]
## [br]
## [note]This [Task] holds a strong reference to [param object] until it is
## completed or canceled.[/note]
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task:
	return from_filtered_signal_name_v(object, signal_name, filter_args)

## Non-vararg variant of [method from_filtered_signal].[br]
## [br]
## Use this form when the filter is already stored in an [Array].
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task:
	return preload("uid://coguo2lmcq4vl").create(signal_, filter_args)

## Creates a [Task] that completes when [param signal_] emits matching arguments.[br]
## [br]
## [b]Parameters:[/b]
## - [param signal_]: The signal to observe.
## - [param filter_args]: Expected argument values. Use [constant SKIP] to ignore
##   an argument.
## [br]
## [b]Returns:[/b] A task whose result is an [Array] containing the signal arguments.
## [codeblock]
## signal s(a, b)
##
## var t := Task.from_filtered_signal(s, 78, true)
## s.emit(45, true)
## s.emit(78, true)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [78, true])
## [/codeblock]
## You can also specify wildcard values ([constant Task.SKIP]) in the filter:
## [codeblock]
## signal s(a, b)
##
## var t := Task.from_filtered_signal(s, Task.SKIP, true)
## s.emit(78, false)
## s.emit(78, true)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [78, true])
## [/codeblock]
## [br]
## The result of this [Task] will be an [Array] containing the signal arguments.
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task:
	return from_filtered_signal_v(signal_, filter_args)

## Non-vararg variant of [method from].[br]
## [br]
## [param init] is the value that [method from] would have received. Pass an
## [Array] to describe a composite INIT such as
## [code][object, &"method", [arg1, arg2]][/code].
static func from_v(init: Variant) -> Task:
	return preload("uid://dy6eonb15bmuf").create(init)

## Creates a [Task] from the specified INIT.[br]
## [br]
## [param init] is normalized according to the following rules:
## [codeblock]
## var t
##
## #
## # The following conversions are supported.
## # Lower items have lower priority.
## #
##
## # Dispatches from_bound_method_name,
## # if a method is defined.
## t = Task.from(Object, String|StringName, Array)
##
## # Dispatches from_filtered_signal_name,
## # if a signal is defined.
## t = Task.from(Object, String|StringName, Array)
##
## # Dispatches from_method_name,
## # if a method is defined.
## t = Task.from(Object, String|StringName)
##
## # Dispatches from_signal_name,
## # if a signal is defined.
## t = Task.from(Object, String|StringName)
##
## # Dispatches from_bound_method_name.
## t = Task.from(Callable, Array)
##
## # Dispatches from_filtered_signal.
## t = Task.from(Signal, Array)
##
## # Wraps specified Task.
## t = Task.from(Task)
##
## # Dispatches from_method_name,
## # if a 'wait' method is defined.
## t = Task.from(Object)
##
## # Dispatches from_signal_name,
## # if a 'completed' signal is defined.
## t = Task.from(Object)
##
## # Dispatches from_method.
## t = Task.from(Callable)
##
## # Dispatches from_signal.
## t = Task.from(Signal)
##
## # Dispatches completed.
## t = Task.from(Variant)
## [/codeblock]
## [b]Returns:[/b] A normalized [Task]. Plain values, including an empty INIT
## array, become an already-completed task with that value as its result.
## [note]A canceled [Task] passed to this method becomes a canceled task
## immediately. A plain [Awaitable] is wrapped and observed.[/note]
static func from(...init: Array) -> Task:
	return from_v(init)

## Creates a continuation [Task] that invokes [param method_name] on [param object]
## after this [Task] completes.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The receiver. It must be valid and must define the method.
## - [param method_name]: The method to call.
## [br]
## [b]Returns:[/b] A task that completes with the continuation's result. If this
## task is canceled, the continuation is not called and the returned task is canceled.
## [codeblock]
## func f():
##     return 123
##
## var t = Task \
##     .completed() \
##     .then_method_name(self, &"f")
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also receive the previous results:
## [codeblock]
## func f(result):
##     return result + 78
##
## var t = Task \
##     .completed(45) \
##     .then_method_name(self, &"f")
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) for cancellation:
## [codeblock]
## func f(result, cancel: Callable):
##     cancel.call()
##     return result + 78
##
## var t = Task \
##     .completed(45) \
##     .then_method_name(self, &"f")
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
## [note]This [Task] holds a strong reference to [param object] until it
## is completed or canceled.[/note]
func then_method_name(object: Object, method_name: StringName) -> Task:
	return preload("uid://cn048monfibu6").create(self, object, method_name)

## Creates a continuation [Task] that invokes [param method] after this [Task] completes.[br]
## [br]
## [b]Parameters:[/b]
## - [param method]: The [Callable] to invoke. It may be a coroutine.
## [br]
## [b]Returns:[/b] A task that completes with the continuation's result. If this
## task is canceled, the continuation is not called and the returned task is canceled.
## [codeblock]
## func f():
##     return 123
##
## var t = Task \
##     .completed() \
##     .then_method(f)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also receive the previous results:
## [codeblock]
## func f(result):
##     return result + 78
##
## var t = Task \
##     .completed(45) \
##     .then_method(f)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) for cancellation:
## [codeblock]
## func f(result, cancel: Callable):
##     cancel.call()
##     return result + 78
##
## var t = Task \
##     .completed(45) \
##     .then_method(f)
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
func then_method(method: Callable) -> Task:
	return preload("uid://ca3x3abwsp84v").create(self, method)

## Non-vararg variant of [method then_bound_method_name].[br]
## [br]
## Use this form when the bound arguments are already stored in an [Array].
## [note]This [Task] holds a strong reference to [param object] until it
## is completed or canceled.[/note]
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task:
	return preload("uid://b3n8qgb5m1eoa").create(self, object, method_name, bind_args)

## Creates a continuation [Task] that invokes the named method on [param object]
## with bound arguments after this [Task] completes.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The receiver. It must be valid and must define the method.
## - [param method_name]: The method to call.
## - [param bind_args]: Arguments prepended to the call. Defaults to none.
## [br]
## [b]Returns:[/b] A task that completes with the continuation's result. If this
## task is canceled, the continuation is not called and the returned task is canceled.
## [codeblock]
## func f(a, b):
##     return a + b + 3
##
## var t = Task \
##     .completed() \
##     .then_bound_method_name(self, &"f", 100, 20)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also receive the previous results:
## [codeblock]
## func f(a, b, result):
##     return a + b + result
##
## var t = Task \
##     .completed(3) \
##     .then_bound_method_name(self, &"f", 100, 20)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) for cancellation:
## [codeblock]
## func f(a, b, result, cancel: Callable):
##     cancel.call()
##     return a + b + result
##
## var t = Task \
##     .completed(3) \
##     .then_bound_method_name(self, &"f", 100, 20)
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
## [note]This [Task] holds a strong reference to [param object] until it
## is completed or canceled.[/note]
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task:
	return then_bound_method_name_v(object, method_name, bind_args)

## Non-vararg variant of [method then_bound_method].[br]
## [br]
## Use this form when the bound arguments are already stored in an [Array].
func then_bound_method_v(method: Callable, bind_args: Array) -> Task:
	return preload("uid://q2b0bc8iovj").create(self, method, bind_args)

## Creates a continuation [Task] that invokes [param method] with bound arguments
## after this [Task] completes.[br]
## [br]
## [b]Parameters:[/b]
## - [param method]: The [Callable] to invoke.
## - [param bind_args]: Arguments prepended to the call. Defaults to none.
## [br]
## [b]Returns:[/b] A task that completes with the continuation's result. If this
## task is canceled, the continuation is not called and the returned task is canceled.
## [codeblock]
## func f(a, b):
##     return a + b + 3
##
## var t = Task \
##     .completed() \
##     .then_bound_method(f, 100, 20)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also receive the previous results:
## [codeblock]
## func f(a, b, result):
##     return a + b + result
##
## var t = Task \
##     .completed(3) \
##     .then_bound_method(f, 100, 20)
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
## You can also specify a method that takes a [Callable] (not [Cancel]) for cancellation:
## [codeblock]
## func f(a, b, result, cancel: Callable):
##     cancel.call()
##     return a + b + result
##
## var t = Task \
##     .completed(3) \
##     .then_bound_method(f, 100, 20)
## var r = await t.wait()
## assert(t.is_canceled())
## assert(r == null)
## [/codeblock]
func then_bound_method(method: Callable, ...bind_args: Array) -> Task:
	return then_bound_method_v(method, bind_args)

## Non-vararg variant of [method then].[br]
## [br]
## [param init] is the value that [method then] would have received. Pass an
## [Array] to describe a composite INIT such as
## [code][object, &"method", [arg1, arg2]][/code].
func then_v(init: Variant) -> Task:
	return preload("uid://cd3h5kvw2d3j1").create(self, init)

## Creates a continuation [Task] from the specified INIT
## that executes asynchronously when this [Task] completes.[br]
## [br]
## [param init] is normalized according to the following rules:
## [codeblock]
## var t
##
## #
## # The following conversions are supported.
## # Lower items have lower priority.
## #
##
## # Dispatches then_bound_method_name,
## # if a method is defined.
## t = Task.completed().then(Object, String|StringName, Array)
##
## # Dispatches then_method_name,
## # if a method is defined,
## t = Task.completed().then(Object, String|StringName)
##
## # Dispatches then_bound_method_name.
## t = Task.completed().then(Callable, Array)
##
## # Wraps the specified Task for continuation.
## t = Task.completed().then(Task)
##
## # Dispatches then_method_name,
## # if a 'wait' method is defined,
## t = Task.completed().then(Object)
##
## # Dispatches then_method.
## t = Task.completed().then(Callable)
##
## # Wraps the specified value for continuation.
## t = Task.completed().then(Variant)
## [/codeblock]
## [b]Returns:[/b] A task that settles after this task and the continuation have
## settled. If this task is canceled, the continuation is not called and the
## returned task is canceled.
func then(...init: Array) -> Task:
	return then_v(init)

## Non-vararg variant of [method all].[br]
## [br]
## [param init_array] is the array of INIT values to wait for.
static func all_v(init_array: Array) -> Task:
	return preload("uid://cnxd2vb5dp1kc").create(init_array)

## Creates a [Task] that completes when all INITs complete and cancels when any INIT cancels.[br]
## [br]
## [b]Parameters:[/b] [param init_array]: INIT values. Each value is normalized by
## [method from].
## [b]Returns:[/b] A task that completes with an [Array] containing each INIT's
## result in input order. If [param init_array] is empty, it completes with an
## empty [Array]. If any INIT cancels, it is canceled.
## [codeblock]
## var t = Task.all(
##     Task.completed(1),
##     2,
##     Task.delay(1.0).then(func(): return 3))
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == [1, 2, 3])
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func all(...init_array: Array) -> Task:
	return all_v(init_array)

## Non-vararg variant of [method all_settled].[br]
## [br]
## [param init_array] is the array of INIT values to wait for.
static func all_settled_v(init_array: Array) -> Task:
	return preload("uid://brrblia7tdcdh").create(init_array)

## Creates a [Task] that completes when all INITs are settled (completed or canceled).[br]
## [br]
## [b]Parameters:[/b] [param init_array]: INIT values. Each value is normalized by
## [method from].
## [b]Returns:[/b] A task that completes with an [Array] containing the settled
## [Task] for each INIT, in input order. This task never cancels because of an
## INIT. If [param init_array] is empty, it completes with an empty [Array].
## [codeblock]
## var t = Task.all_settled(
##     Task.completed(1),
##     2,
##     Task.canceled())
## var r = await t.wait()
## assert(t.is_completed())
## assert(r[0] is Task and r[0].is_completed() and await r[0].wait() == 1)
## assert(r[1] is Task and r[1].is_completed() and await r[1].wait() == 2)
## assert(r[2] is Task and r[2].is_canceled())
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func all_settled(...init_array: Array) -> Task:
	return all_settled_v(init_array)

## Non-vararg variant of [method any].[br]
## [br]
## [param init_array] is the array of INIT values to wait for.
static func any_v(init_array: Array) -> Task:
	return preload("uid://lpwvjqgnxuht").create(init_array)

## Creates a [Task] that completes when any INIT completes and cancels when all INITs cancel.[br]
## [br]
## [b]Parameters:[/b] [param init_array]: INIT values. Each value is normalized by
## [method from].
## [b]Returns:[/b] A task that completes with the first completed INIT's result.
## It cancels if [param init_array] is empty or if all INITs cancel.
## [codeblock]
## var t = Task.any(
##     Task.delay(0.5),
##     Task.delay(1.0),
##     Task.delay(1.5))
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 0.5)
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func any(...init_array: Array) -> Task:
	return any_v(init_array)

## Non-vararg variant of [method race].[br]
## [br]
## [param init_array] is the array of INIT values to wait for.
static func race_v(init_array: Array) -> Task:
	return preload("uid://cmi00b5f5yllh").create(init_array)

## Creates a [Task] that completes when any INIT is settled (completed or canceled).[br]
## [br]
## [b]Parameters:[/b] [param init_array]: INIT values. Each value is normalized by
## [method from].
## [b]Returns:[/b] A task that completes with the first settled INIT as a [Task]
## value, even when that INIT was canceled. If [param init_array] is empty, the
## returned task stays pending forever.
## [codeblock]
## var t = Task.race(
##     Task.delay(0.5),
##     Task.delay(1.0),
##     Task.delay(1.5))
## var r = await t.wait()
## assert(t.is_completed())
## assert(r is Task and r.is_completed() and await r.wait() == 0.5)
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func race(...init_array: Array) -> Task:
	return race_v(init_array)

## Non-vararg variant of [method count].[br]
## [br]
## [param init_array] is the array of INIT values to wait for.
static func count_v(init_array: Array) -> Task:
	return preload("uid://b75nn4js3751i").create(init_array)

## Creates a [Task] that completes when all INITs are settled (completed or canceled).[br]
## [br]
## This is a variant of [method all_settled] whose result is the number of
## completed INITs.
## [b]Parameters:[/b] [param init_array]: INIT values. Each value is normalized by
## [method from].
## [b]Returns:[/b] A task that completes with the number of completed INITs. An
## empty [param init_array] completes with [code]0[/code].
## [codeblock]
## var t = Task.count(
##     Task.completed(1),
##     Task.delay(1.0),
##     Task.canceled())
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 2)
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func count(...init_array: Array) -> Task:
	return count_v(init_array)

## Non-vararg variant of [method index].[br]
## [br]
## [param init_array] is the array of INIT values to wait for.
static func index_v(init_array: Array) -> Task:
	return preload("uid://n2jvnobx3ut2").create(init_array)

## Creates a [Task] that completes with the index of the first completed INIT.[br]
## [br]
## This is a variant of [method race] whose result is an index instead of a
## [Task].
## [b]Parameters:[/b] [param init_array]: INIT values. Each value is normalized by
## [method from].
## [b]Returns:[/b] A task that completes with the zero-based index of the first
## completed INIT. It cancels if [param init_array] is empty or if all INITs cancel.
## [codeblock]
## var t = Task.index(
##     Task.delay(1.5),
##     Task.completed(),
##     Task.delay(1.5))
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 1)
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func index(...init_array: Array) -> Task:
	return index_v(init_array)

## Creates a [Task] that completes after [param timeout] seconds.[br]
## [br]
## [b]Parameters:[/b]
## - [param timeout]: Delay in seconds. It becomes the task's result.
## - [param ignore_pause]: If [code]true[/code], the timer keeps running while the tree is paused.
## - [param ignore_time_scale]: If [code]true[/code], [member Engine.time_scale] is ignored.
## [br]
## [b]Returns:[/b] A task that completes with [param timeout], or cancels when
## [param timeout] is negative. A zero timeout completes immediately with
## [code]0.0[/code].
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task:
	return preload("uid://bppd7tb4n1byo").create(timeout, ignore_pause, ignore_time_scale)

## Creates a [Task] that completes at the end of the current processing turn.[br]
## [br]
## [b]Returns:[/b] A task that completes with [code]null[/code] after the current
## deferred call queue has run.
static func defer() -> Task:
	return preload("uid://blnmsxbc1sf0s").create()

## Creates a [Task] that completes at the start of the next idle frame.[br]
## [br]
## [b]Returns:[/b] A task that completes with the process delta
## ([method Node.get_process_delta_time]) of that frame.
static func defer_idle_frame() -> Task:
	return preload("uid://b2ucefd0wgybp").create()

## Creates a [Task] that completes at the end of the next idle frame.[br]
## [br]
## [b]Returns:[/b] A task that completes with the process delta
## ([method Node.get_process_delta_time]) of that frame.
static func defer_idle() -> Task:
	return preload("uid://yk0efk6nma17").create()

## Creates a [Task] that completes at the start of the next physics frame.[br]
## [br]
## [b]Returns:[/b] A task that completes with the physics delta
## ([method Node.get_physics_process_delta_time]) of that frame.
static func defer_physics_frame() -> Task:
	return preload("uid://g360wy8jd2rd").create()

## Creates a [Task] that completes at the end of the next physics frame.[br]
## [br]
## [b]Returns:[/b] A task that completes with the physics delta
## ([method Node.get_physics_process_delta_time]) of that frame.
static func defer_physics() -> Task:
	return preload("uid://bf0sk3v7efpkv").create()

## Creates a [Task] that unwraps nested [Awaitable] results.[br]
## [br]
## [b]Parameters:[/b] [param depth]: Number of nested [Awaitable] layers to
## unwrap. [code]0[/code] wraps the current task without unwrapping; a negative
## value returns a canceled task.
## [b]Returns:[/b] A task that completes with the fully or partially unwrapped result.
## [codeblock]
## var t := Task \
##     .completed(Task.completed(123)) \
##     .unwrap()
## var r = await t.wait()
## assert(t.is_completed())
## assert(r == 123)
## [/codeblock]
func unwrap(depth := 1) -> Task:
	return preload("uid://dwir0mp1m53qc").create(self, depth)

## Creates a [Task] that loads a resource on a worker thread.[br]
## [br]
## [b]Parameters:[/b]
## - [param resource_path]: Path passed to [method ResourceLoader.load_threaded_request].
## - [param resource_type]: Expected resource type, for example [code]&"PackedScene"[/code].
## - [param cache_mode]: Cache behavior. Defaults to [constant ResourceLoader.CACHE_MODE_IGNORE].
## [br]
## [b]Returns:[/b] A task that completes with the loaded resource, or cancels if
## the path/type is invalid or loading fails.
## [codeblock]
## var t := Task.load("res://MyScene.tscn", &"PackedScene")
## var r: Variant = await t.wait()
## if t.is_completed():
##     var s: Node = (r as PackedScene).instantiate()
##     add_child(s)
## [/codeblock]
static func load(resource_path: String, resource_type: StringName, cache_mode := ResourceLoader.CACHE_MODE_IGNORE) -> Task:
	return preload("uid://bphmwv25grocp").create(resource_path, resource_type, cache_mode)

## Creates a [Task] for an HTTP GET request.[br]
## [br]
## [b]Parameters:[/b]
## - [param url]: Request URL.
## - [param headers]: Extra request headers.
## - [param timeout]: Request timeout in seconds. [code]0[/code] means no timeout;
##   a negative value returns a canceled task.
## [br]
## [b]Returns:[/b] A task that completes with a result [Dictionary] containing
## [code]&"status_code"[/code], [code]&"headers"[/code] and [code]&"body"[/code].
## It cancels on timeout or request failure (for example a connection error).
## HTTP error status codes such as [code]404[/code] still complete with the
## response body.
## [codeblock]
## var t := Task.http_get("https://http.codes/200", [], 1.0)
## var r: Variant = await t.wait()
## if t.is_completed():
##     print(r.body.get_string_from_utf8())
## [/codeblock]
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_GET,
		url,
		headers,
		"",
		timeout,
		&"Task.http_get")

## Creates a [Task] for an HTTP HEAD request.[br]
## [br]
## Same parameters and result format as [method http_get].
static func http_head(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_HEAD,
		url,
		headers,
		"",
		timeout,
		&"Task.http_head")

## Creates a [Task] for an HTTP POST request.[br]
## [br]
## Same parameters and result format as [method http_get].
## [param body] is sent as the request body.
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_POST,
		url,
		headers,
		body,
		timeout,
		&"Task.http_post")

## Creates a [Task] for an HTTP PUT request.[br]
## [br]
## Same parameters and result format as [method http_get].
## [param body] is sent as the request body.
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_PUT,
		url,
		headers,
		body,
		timeout,
		&"Task.http_put")

## Creates a [Task] for an HTTP DELETE request.[br]
## [br]
## Same parameters and result format as [method http_get].
## [param body] is sent as the request body.
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_DELETE,
		url,
		headers,
		body,
		timeout,
		&"Task.http_delete")

## Creates a [Task] for an HTTP OPTIONS request.[br]
## [br]
## Same parameters and result format as [method http_get].
## [param body] is sent as the request body.
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_OPTIONS,
		url,
		headers,
		body,
		timeout,
		&"Task.http_options")

## Creates a [Task] for an HTTP PATCH request.[br]
## [br]
## Same parameters and result format as [method http_get].
## [param body] is sent as the request body.
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task:
	const HTTP_CLASS := preload("uid://brinc67lpo30a")
	return HTTP_CLASS.create(
		HTTP_CLASS.METHOD_PATCH,
		url,
		headers,
		body,
		timeout,
		&"Task.http_patch")

## Creates and awaits [method all_v] in one call.[br]
## [br]
## [param init_array]: INIT values to wait for. [param cancel]: optional
## cancellation source. [b]Returns:[/b] an [Array] of results, or [code]null[/code]
## if canceled.
## [codeblock]
## var r = await Task.wait_all_v([
##     Task.completed(1),
##     2,
##     Task.delay(1.0).then(func(): return 3),
## ])
## assert(r == [1, 2, 3])
## [/codeblock]
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant:
	return await all_v(init_array).wait(cancel)

## Creates and awaits [method all_settled_v] in one call.[br]
## [br]
## [param init_array]: INIT values to wait for. [param cancel]: optional
## cancellation source. [b]Returns:[/b] an [Array] of settled [Task]s, or
## [code]null[/code] if canceled.
## [codeblock]
## var r = await Task.wait_all_settled_v([
##     Task.completed(1),
##     2,
##     Task.canceled(),
## ])
## assert(r[0] is Task and r[0].is_completed() and await r[0].wait() == 1)
## assert(r[1] is Task and r[1].is_completed() and await r[1].wait() == 2)
## assert(r[2] is Task and r[2].is_canceled())
## [/codeblock]
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant:
	return await all_settled_v(init_array).wait(cancel)

## Creates and awaits [method any_v] in one call.[br]
## [br]
## [param init_array]: INIT values to wait for. [param cancel]: optional
## cancellation source. [b]Returns:[/b] the first completed result, or
## [code]null[/code] if canceled.
## [codeblock]
## var r = await Task.wait_any_v([
##     Task.delay(0.5),
##     Task.delay(1.0),
##     Task.delay(1.5),
## ])
## assert(r == 0.5)
## [/codeblock]
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant:
	return await any_v(init_array).wait(cancel)

## Creates and awaits [method race_v] in one call.[br]
## [br]
## [param init_array]: INIT values to wait for. [param cancel]: optional
## cancellation source. [b]Returns:[/b] the first settled [Task], or [code]null[/code]
## if canceled.
## [codeblock]
## var r = await Task.wait_race_v([
##     Task.delay(0.5),
##     Task.delay(1.0),
##     Task.delay(1.5),
## ])
## assert(r is Task and r.is_completed() and await r.wait() == 0.5)
## [/codeblock]
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant:
	return await race_v(init_array).wait(cancel)

## Creates and awaits [method count_v] in one call.[br]
## [br]
## [param init_array]: INIT values to wait for. [param cancel]: optional
## cancellation source. [b]Returns:[/b] the number of completed INITs, or
## [code]null[/code] if canceled.
## [codeblock]
## var r = await Task.wait_count_v([
##     Task.completed(1),
##     Task.delay(1.0),
##     Task.canceled(),
## ])
## assert(r == 2)
## [/codeblock]
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant:
	return await count_v(init_array).wait(cancel)

## Creates and awaits [method index_v] in one call.[br]
## [br]
## [param init_array]: INIT values to wait for. [param cancel]: optional
## cancellation source. [b]Returns:[/b] the index of the first completed INIT, or
## [code]null[/code] if canceled.
## [codeblock]
## var r = await Task.wait_index_v([
##     Task.delay(1.5),
##     Task.completed(),
##     Task.delay(1.5),
## ])
## assert(r == 1)
## [/codeblock]
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant:
	return await index_v(init_array).wait(cancel)

## Creates and awaits [method delay] in one call.[br]
## [br]
## [param timeout]: Delay in seconds. [param ignore_pause] and
## [param ignore_time_scale] are forwarded to [method delay]. [param cancel]:
## optional cancellation source. [b]Returns:[/b] the delay value, or [code]null[/code]
## if canceled.
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant:
	return await delay(timeout, ignore_pause, ignore_time_scale).wait(cancel)

## Creates and awaits [method defer] in one call.[br]
## [br]
## [param cancel]: optional cancellation source. [b]Returns:[/b] [code]null[/code]
## when completed. The result is also [code]null[/code] when canceled, so create
## the task directly with [method defer] when the two cases must be distinguished.
static func wait_defer(cancel: Cancel = null) -> Variant:
	return await defer().wait(cancel)

## Creates and awaits [method defer_idle_frame] in one call.[br]
## [br]
## [param cancel]: optional cancellation source. [b]Returns:[/b] the process delta,
## or [code]null[/code] if canceled.
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant:
	return await defer_idle_frame().wait(cancel)

## Creates and awaits [method defer_idle] in one call.[br]
## [br]
## [param cancel]: optional cancellation source. [b]Returns:[/b] the process delta,
## or [code]null[/code] if canceled.
static func wait_defer_idle(cancel: Cancel = null) -> Variant:
	return await defer_idle().wait(cancel)

## Creates and awaits [method defer_physics_frame] in one call.[br]
## [br]
## [param cancel]: optional cancellation source. [b]Returns:[/b] the physics delta,
## or [code]null[/code] if canceled.
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant:
	return await defer_physics_frame().wait(cancel)

## Creates and awaits [method defer_physics] in one call.[br]
## [br]
## [param cancel]: optional cancellation source. [b]Returns:[/b] the physics delta,
## or [code]null[/code] if canceled.
static func wait_defer_physics(cancel: Cancel = null) -> Variant:
	return await defer_physics().wait(cancel)

## Returns [code]true[/code] if this [Task] is completed (a result is available).[br]
## [br]
## Equivalent to [method get_state][code] == [/code][constant STATE_COMPLETED].
## This method never changes the state.
func is_completed() -> bool:
	return get_state() == STATE_COMPLETED

## Returns [code]true[/code] if this [Task] is canceled (no result).[br]
## [br]
## Equivalent to [method get_state][code] == [/code][constant STATE_CANCELED].
## This method never changes the state.
func is_canceled() -> bool:
	return get_state() == STATE_CANCELED

## Returns [code]true[/code] while this [Task] is pending (neither completed nor canceled).[br]
## [br]
## Equivalent to [method get_state] being either [constant STATE_PENDING] or
## [constant STATE_PENDING_WITH_WAITERS]. Use this method instead of comparing
## against both pending constants manually.
func is_pending() -> bool:
	var state := get_state()
	return \
		state == STATE_PENDING or \
		state == STATE_PENDING_WITH_WAITERS

## Returns the debug name of this [Task], for example [code]&"Task.delay"[/code].[br]
## [br]
## The name describes how the task was created and is not unique. Use
## [method Object.get_instance_id] when a unique identity is required.
@abstract
func get_name() -> StringName

## Returns the current state of this [Task].[br]
## [br]
## The result is one of [constant STATE_PENDING],
## [constant STATE_PENDING_WITH_WAITERS], [constant STATE_COMPLETED] or
## [constant STATE_CANCELED]. Prefer [method is_pending], [method is_completed]
## and [method is_canceled] unless the exact pending state matters.
@abstract
func get_state() -> int

## Waits until this [Task] is settled (completed or canceled).[br]
## [br]
## [b]Parameters:[/b] [param cancel]: Optional cancellation source. If it requests
## cancellation before this task settles, the wait is interrupted and this task
## is canceled.
## [b]Returns:[/b] The result if completed, or [code]null[/code] if canceled.
## [codeblock]
## var t = Task.completed(123)
## var r = await t.wait()
## assert(r == 123)
## [/codeblock]
## You can also interrupt by passing [Cancel].
## [codeblock]
## signal s
##
## var c = Cancel.timeout(1.0)
## var t = Task.from_signal(s)
## var r = await t.wait(c)
## match t.get_state():
##     STATE_COMPLETED:
##         pass
##     STATE_CANCELED:
##         pass
## [/codeblock]
## After [method wait] returns processing, including when interrupted by [Cancel],
## [method get_state] will always be either [constant STATE_COMPLETED] or [constant STATE_CANCELED].
## (And, if it derives [Task], it must be implemented to be so.)[br]
## [br]
## [note]This method must be called with the [code]await[/code] keyword. If
## the task was already settled, it returns immediately with the stored result.[/note]
@abstract
func wait(cancel: Cancel = null) -> Variant

#-------------------------------------------------------------------------------

func _to_string() -> String:
	const AUTOLOAD_CLASS := preload("uid://d4ixdr1hdia5t")

	var prefix: String
	match get_state():
		STATE_PENDING:
			prefix = AUTOLOAD_CLASS.get_message(&"TASK_STATE_PENDING")
		STATE_PENDING_WITH_WAITERS:
			prefix = AUTOLOAD_CLASS.get_message(&"TASK_STATE_PENDING_WITH_WAITERS")
		STATE_CANCELED:
			prefix = AUTOLOAD_CLASS.get_message(&"TASK_STATE_CANCELED")
		STATE_COMPLETED:
			prefix = AUTOLOAD_CLASS.get_message(&"TASK_STATE_COMPLETED")
		_:
			assert(false)
	return &"%s<%s#%d>" % [
		prefix,
		get_name(),
		get_instance_id(),
	]
