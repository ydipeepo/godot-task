## Base class for implementing custom [Cancel]s.
##
## Derive from [CustomCancel] when cancellation comes from an external event.
## Call [method request] exactly once when the event happens; [method finalize]
## is then called exactly once.
##
## [b]Minimal implementation[/b]
## [codeblock]
## class MyCancel extends CustomCancel:
##     func _init() -> void:
##         super(&"MyCancel")
##         # Call request() when the external event occurs.
##
##     func finalize() -> void:
##         pass # disconnect signals, release resources, ...
## [/codeblock]
##
## If the cancellation source can get stuck, derive from
## [MonitoredCustomCancel] so the add-on can detect and request it.
@abstract
class_name CustomCancel extends Cancel

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Returns whether [method request] has been called.[br]
## [br]
## Implements [method Cancel.is_requested]. Once this returns [code]true[/code], it
## never returns [code]false[/code] again.
func is_requested() -> bool:
	return _requested

## Returns the debug name passed to the constructor.[br]
## [br]
## Implements [method Cancel.get_name]. The name is not unique.
func get_name() -> StringName:
	return _name

## Requests cancellation.[br]
## [br]
## Emits [signal Cancel.requested] and calls [method finalize] on the first call.
## Later calls are ignored, so this method is safe to call more than once.
func request() -> void:
	if not _requested:
		_requested = true
		requested.emit()
		finalize()

## Called exactly once when cancellation is requested.[br]
## [br]
## Override this method to disconnect signals and release resources.
## [note]This method is called by the framework. Do [b]not[/b] call it
## directly.[/note]
@abstract
func finalize() -> void

#-------------------------------------------------------------------------------

var _name: StringName
var _requested: bool

func _init(name: StringName) -> void:
	_name = name
