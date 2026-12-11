## Represents a cooperative cancellation request for a [Task].
##
## A [Cancel] starts pending and changes to requested exactly once. It never
## returns to pending. Tasks observe it through [method Task.wait] and stop
## waiting when [signal requested] is emitted.
##
## [b]Lifecycle[/b]
## [codeblock]
## pending -> requested (terminal)
## [/codeblock]
##
## [b]AI usage[/b]
## - Pass a [Cancel] as the last argument of [method Task.wait] to bound the wait.
## - Use [method merged] to combine several cancellation sources.
## - Use [method timeout] for deadlines and [method deferred] for "next frame".
## - Do not instantiate classes whose names start with an underscore.
@abstract
class_name Cancel

#-------------------------------------------------------------------------------
#	CONSTANTS
#-------------------------------------------------------------------------------

## Wildcard filter value used by [method from_filtered_signal] and
## [method from_filtered_signal_name].[br]
## [br]
## When an element of the filter [Array] is [constant SKIP], that signal argument
## is not compared and matches any value.
const SKIP: Object = preload("uid://h5d5lq37w8xf")

#-------------------------------------------------------------------------------
#	SIGNALS
#-------------------------------------------------------------------------------

## Emitted exactly once, when cancellation is requested.[br]
## [br]
## Check [method is_requested] for the current state instead of relying on the
## signal when the request may already have happened.
signal requested

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Creates a [Cancel] that is already requested.[br]
## [br]
## [b]Returns:[/b] A cancel source whose [method is_requested] is [code]true[/code].
static func canceled() -> Cancel:
	return preload("uid://bsdobpeu7yvx4").create()

## Creates a pending [Cancel] together with the callable that requests it.[br]
## [br]
## [b]Returns:[/b] [code][Cancel, request: Callable][/code].
## [codeblock]
## var opers = Cancel.with_operators()
## # opers[0] is Cancel
## # opers[1] is Callable for request
##
## # ...
##
## opers[1].call()
##
## # ...
## [/codeblock]
## [note]Call [code]request[/code] only once. Further calls are ignored.[/note]
static func with_operators() -> Array:
	return preload("uid://bnflow2f1f7si").create()

## Creates a [Cancel] that requests when the named signal on [param object] is emitted.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The signal owner. It must be valid and must define the signal.
## - [param signal_name]: The signal to observe. Defaults to [code]&"completed"[/code].
## [b]Returns:[/b] A cancel source that requests on the next signal emission.
## [codeblock]
## signal s
##
## var c = Cancel.from_signal_name(self, &"s")
## assert(not c.is_requested())
## s.emit()
## assert(c.is_requested())
## [/codeblock]
## [note]This [Cancel] holds a strong reference to [param object] until it
## is requested.[/note]
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel:
	return preload("uid://l85v06xkgrgj").create(object, signal_name)

## Creates a [Cancel] that requests when [param signal_] is emitted.[br]
## [br]
## [b]Parameters:[/b] [param signal_]: The signal to observe. It must be associated
## with a live object.
## [b]Returns:[/b] A cancel source that requests on the next signal emission.
## [codeblock]
## signal s
##
## var c = Cancel.from_signal(s)
## assert(not c.is_requested())
## s.emit()
## assert(c.is_requested())
## [/codeblock]
static func from_signal(signal_: Signal) -> Cancel:
	return preload("uid://ctiex620tibef").create(signal_)

## Non-vararg variant of [method from_filtered_signal_name].[br]
## [br]
## Use this form when the filter is already stored in an [Array].
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel:
	return preload("uid://bub3cmd8nxibq").create(object, signal_name, filter_args)

## Creates a [Cancel] that requests when the named signal emits matching arguments.[br]
## [br]
## [b]Parameters:[/b]
## - [param object]: The signal owner. It must be valid and must define the signal.
## - [param signal_name]: The signal to observe.
## - [param filter_args]: Expected argument values. Use [constant SKIP] to ignore
##   an argument.
## [b]Returns:[/b] A cancel source that requests on the first matching emission.
## [codeblock]
## signal s(a, b)
##
## var c = Cancel.from_filtered_signal_name(self, &"s", 78, true)
## s.emit(45, true)
## assert(not c.is_requested())
## s.emit(78, true)
## assert(c.is_requested())
## [/codeblock]
## You can also specify wildcard values ([constant Cancel.SKIP]) in the filter:
## [codeblock]
## signal s(a, b)
##
## var c = Cancel.from_filtered_signal_name(self, &"s", Cancel.SKIP, true)
## s.emit(78, false)
## assert(not c.is_requested())
## s.emit(78, true)
## assert(c.is_requested())
## [/codeblock]
## [note]This [Cancel] holds a strong reference to [param object] until it
## is requested.[/note]
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel:
	return from_filtered_signal_name_v(object, signal_name, filter_args)

## Non-vararg variant of [method from_filtered_signal].[br]
## [br]
## Use this form when the filter is already stored in an [Array].
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel:
	return preload("uid://bmknywcx0x54t").create(signal_, filter_args)

## Creates a [Cancel] that requests when [param signal_] emits matching arguments.[br]
## [br]
## [b]Parameters:[/b] [param signal_]: The signal to observe.
## [param filter_args]: Expected argument values. Use [constant SKIP] to ignore an
## argument.
## [b]Returns:[/b] A cancel source that requests on the first matching emission.
## [codeblock]
## signal s(a, b)
##
## var c = Cancel.from_filtered_signal(s, 78, true)
## s.emit(45, true)
## assert(not c.is_requested())
## s.emit(78, true)
## assert(c.is_requested())
## [/codeblock]
## You can also specify wildcard values ([constant Cancel.SKIP]) in the filter:
## [codeblock]
## signal s(a, b)
##
## var c = Cancel.from_filtered_signal(s, Cancel.SKIP, true)
## s.emit(78, false)
## assert(not c.is_requested())
## s.emit(78, true)
## assert(c.is_requested())
## [/codeblock]
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel:
	return from_filtered_signal_v(signal_, filter_args)

## Non-vararg variant of [method from].[br]
## [br]
## [param init] is the argument array that [method from] would have received.
## For example, [code]Cancel.from_v([Cancel.deferred()])[/code].
static func from_v(init: Array) -> Cancel:
	return preload("uid://bconh3xtshs17").create(init)

## Creates a [Cancel] from the specified INIT.[br]
## [br]
## [param init] is normalized according to the following rules:
## [codeblock]
## var c
##
## #
## # The following conversions are supported.
## # Lower items have lower priority.
## #
##
## # Dispatches from_filtered_signal_name,
## # if a signal is defined.
## c = Cancel.from(Object, String|StringName, Array)
##
## # Dispatches from_signal_name.
## c = Cancel.from(Object, String|StringName)
##
## # Dispatches from_filtered_signal.
## c = Cancel.from(Signal, Array)
##
## # Dispatches from_signal.
## c = Cancel.from(Signal)
##
## # Wraps specified Cancel.
## c = Cancel.from(Cancel)
##
## # Dispatches from_signal_name with the 'completed' signal.
## c = Cancel.from(Object)
##
## # Dispatches canceled.
## c = Cancel.from()
## [/codeblock]
## [b]Returns:[/b] A normalized [Cancel]. An empty INIT array means
## [method canceled].
## [note]An already-requested [Cancel] passed to this method becomes a
## requested cancel immediately. A non-[Cancel] [Object] is treated as a signal
## owner, and any other invalid INIT returns a requested cancel.[/note]
static func from(...init: Array) -> Cancel:
	return from_v(init)

## Creates a [Cancel] that requests after [param timeout_] seconds.[br]
## [br]
## [b]Parameters:[/b]
## - [param timeout_]: Delay in seconds. A value of [code]0[/code] or less
##   requests cancellation immediately.
## - [param ignore_pause]: If [code]true[/code], the timer keeps running while the tree is paused.
## - [param ignore_time_scale]: If [code]true[/code], [member Engine.time_scale] is ignored.
## [b]Returns:[/b] A cancel source that requests on timeout.
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel:
	return preload("uid://d3u8y2qpll7io").create(timeout_, ignore_pause, ignore_time_scale)

## Creates a [Cancel] that requests at the end of the current frame.[br]
## [br]
## [b]Returns:[/b] A cancel source that calls [method CustomCancel.request]
## deferred once.
static func deferred() -> Cancel:
	return preload("uid://8e88hxdgbwum").create()

## Non-vararg variant of [method merged].[br]
## [br]
## [param init_array] is the array of INIT values to merge.
static func merged_v(init_array: Array) -> Cancel:
	return preload("uid://cda587qvy7bi5").create(init_array)

## Creates a [Cancel] that requests when any INIT requests.[br]
## [br]
## [b]Parameters:[/b] [param init_array]: Cancellation sources or INIT values.
## Each value is normalized by [method from].
## [b]Returns:[/b] A merged cancel source. An empty array returns an
## already-requested cancel.
## [codeblock]
## var c = Cancel.merged(
##     Cancel.canceled(),
##     Cancel.deferred(),
##     Cancel.timeout(1.0))
## [/codeblock]
## [note]INIT (each component of [param init_array]) will be normalized according to the [method from] rule.[/note]
static func merged(...init_array: Array) -> Cancel:
	return merged_v(init_array)

## Returns whether cancellation has been requested.[br]
## [br]
## Once this method returns [code]true[/code], it keeps returning [code]true[/code].
@abstract
func is_requested() -> bool

## Returns the debug name of this [Cancel], for example
## [code]&"Cancel.timeout"[/code].[br]
## [br]
## The name describes how the cancel was created and is not unique.
@abstract
func get_name() -> StringName

#-------------------------------------------------------------------------------

func _to_string() -> String:
	const AUTOLOAD_CLASS := preload("uid://d4ixdr1hdia5t")

	var prefix := AUTOLOAD_CLASS.get_message(
		&"CANCEL_STATE_REQUESTED"
		if is_requested() else
		&"CANCEL_STATE_PENDING")
	return &"%s<%s#%d>" % [
		prefix,
		get_name(),
		get_instance_id(),
	]
