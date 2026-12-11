## Base class for implementing custom [Task]s.
##
## Derive from [CustomTask] to connect an external event to a [Task]. Call
## [method release_complete] or [method release_cancel] exactly once when the
## operation settles; [method finalize] is then called exactly once.
##
## [b]Minimal implementation[/b]
## [codeblock]
## class MyTask extends CustomTask:
##     func _init() -> void:
##         super(&"MyTask")
##         release_complete.call_deferred(123)
##
##     func finalize() -> void:
##         pass # disconnect signals, release resources, ...
## [/codeblock]
##
## [b]Waiting for another task[/b]
## When a custom task awaits another [CustomTask], use
## [method temporary_wait] / [method temporary_release] instead of
## [method Task.wait] so the inner task is not disturbed by the outer wait.
## When it awaits a plain [Task], pass [method get_cascade_cancel] as the cancel
## argument.
##
## If a custom task can wait forever because of a bug, derive from
## [MonitoredCustomTask] so the add-on can detect and cancel the deadlock.
@abstract
class_name CustomTask extends Task

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Returns the debug name passed to the constructor.[br]
## [br]
## Implements [method Task.get_name]. The name is not unique.
func get_name() -> StringName:
	return _name

## Returns the current state maintained by this class.[br]
## [br]
## Implements [method Task.get_state]. The value is always one of the
## [code]Task.STATE_*[/code] constants.
func get_state() -> int:
	return _state

## Returns a [Cancel] that is requested when this task settles.[br]
## [br]
## Pass this cancel to [method Task.wait] for the tasks this task awaits. When
## this task completes or is canceled, the returned cancel is requested, which
## stops the child waits and prevents leaking pending children.
## [br]
## [br]
## [b]Returns:[/b] A shared cancel source owned by this task. Do not request it
## manually; this task requests it in [method release_complete] and
## [method release_cancel]. If the task is already settled, the returned cancel
## is requested immediately.
func get_cascade_cancel() -> Cancel:
	if _cascade.is_empty():
		_cascade = Cancel.with_operators()
	if \
		(_state == STATE_COMPLETED or _state == STATE_CANCELED) and \
		not _cascade[0].is_requested():

		_cascade[1].call()
	return _cascade[0]

## Waits until this task is settled.[br]
## [br]
## Implements [method Task.wait]. The state becomes
## [constant Task.STATE_PENDING_WITH_WAITERS] while a caller is blocked, then
## returns the stored result.
## [param cancel]: Optional cancellation source. A request cancels this task.
## [b]Returns:[/b] The stored result, or [code]null[/code] if canceled.
## [note]The result is returned as stored; inspect [method Task.is_completed]
## and [method Task.is_canceled] when [code]null[/code] is ambiguous.[/note]
## [note]Calling [method release_complete] or [method release_cancel] is
## only valid once.[/note]
func wait(cancel: Cancel = null) -> Variant:
	if _state == STATE_PENDING:
		_state = STATE_PENDING_WITH_WAITERS
	if _state == STATE_PENDING_WITH_WAITERS:
		if not is_instance_valid(cancel) or cancel.requested.is_connected(release_cancel):
			while await _release != null: pass
		elif not cancel.is_requested():
			cancel.requested.connect(release_cancel)
			while await _release != null: pass
			cancel.requested.disconnect(release_cancel)
		else:
			release_cancel()
	return _result

## Stores [param result], transitions to [constant Task.STATE_COMPLETED], and
## releases blocked [method Task.wait] callers.[br]
## [br]
## [param result]: The value returned by [method wait]. Defaults to [code]null[/code].
## [note]Call this exactly once per instance. Calling it after the task is
## already settled has no effect.[/note]
func release_complete(result: Variant = null) -> void:
	match _state:
		STATE_PENDING:
			_result = result
			_state = STATE_COMPLETED
			if not _cascade.is_empty():
				_cascade[1].call()
			finalize()
		STATE_PENDING_WITH_WAITERS:
			_result = result
			_state = STATE_COMPLETED
			if not _cascade.is_empty():
				_cascade[1].call()
			finalize()
			_release.emit(null)
	_temporary_released.clear()

## Transitions to [constant Task.STATE_CANCELED] and releases blocked
## [method Task.wait] callers.[br]
## [br]
## [note]Call this exactly once per instance. Calling it after the task is
## already settled has no effect.[/note]
func release_cancel() -> void:
	match _state:
		STATE_PENDING:
			_state = STATE_CANCELED
			if not _cascade.is_empty():
				_cascade[1].call()
			finalize()
		STATE_PENDING_WITH_WAITERS:
			_state = STATE_CANCELED
			if not _cascade.is_empty():
				_cascade[1].call()
			finalize()
			_release.emit(null)
	_temporary_released.clear()

## Waits for another [CustomTask] without registering a [method Task.wait] side
## effect on it.[br]
## [br]
## Use this instead of [method Task.wait] when one custom task waits for another.
## Unlike [method Task.wait], this method does not connect the caller's cancel and
## can be released selectively with [method temporary_release].
## [param object]: The waiting object. Pass [code]self[/code].
## [b]Returns:[/b] The stored result when released.
## A release that happened before this call is remembered, so it is not lost.
## [codeblock]
## var result: Variant
## if task is CustomTask:
##     result = await task.temporary_wait(self)
## else:
##     result = await task.wait(cascade_cancel)
## [/codeblock]
## [note]If you call [method temporary_wait], you must also call [method temporary_release] as a pair.[/note]
func temporary_wait(object: Object) -> Variant:
	var object_id := object.get_instance_id() if is_instance_valid(object) else 0
	if _temporary_released.has(object_id):
		return _result
	if _state == STATE_PENDING:
		_state = STATE_PENDING_WITH_WAITERS
	if _state == STATE_PENDING_WITH_WAITERS:
		while true:
			if _temporary_released.has(object_id):
				break
			var source: Object = await _release
			if source == null or source == object: break
	return _result

## Releases a wait created by [method temporary_wait] for [param object].[br]
## [br]
## [param object]: The same object passed to [method temporary_wait].
## The first release for each object is remembered even if no waiter is active,
## and later calls for the same object are ignored.
## [note]Every [method temporary_wait] call needs a matching call to this
## method, normally from [method finalize].[/note]
## [codeblock]
## if task is CustomTask:
##     task.temporary_release(self)
## [/codeblock]
## [note]If you call [method temporary_wait], you must also call [method temporary_release] as a pair.[/note]
func temporary_release(object: Object) -> void:
	if not is_instance_valid(object):
		return
	var object_id := object.get_instance_id()
	if _temporary_released.has(object_id):
		return
	if _state != STATE_PENDING and _state != STATE_PENDING_WITH_WAITERS:
		return
	_temporary_released[object_id] = true
	if _state == STATE_PENDING_WITH_WAITERS:
		_release.emit(object)

## Called exactly once when this task settles (completed or canceled).[br]
## [br]
## Override this method to disconnect signals, release resources, and call
## [method temporary_release] for any task this instance is still waiting on.
## [note]This method is called by the framework. Do [b]not[/b] call it
## directly.[/note]
@abstract
func finalize() -> void

#-------------------------------------------------------------------------------

signal _release(object: Object)

var _name: StringName
var _state: int = STATE_PENDING
var _result: Variant
var _cascade: Array
var _temporary_released: Dictionary[int, bool]

func _init(name: StringName) -> void:
	_name = name
