## [CustomCancel] that reports deadlocks to the add-on monitor.
##
## Derive from [MonitoredCustomCancel] instead of [CustomCancel] when a custom
## cancel source can get stuck. Implement [method is_indefinitely_pending] to
## describe the deadlock condition. The monitor checks pending instances once
## per frame and requests cancellation after
## [code]godot_task/monitor/confirm_frames[/code] consecutive [code]true[/code]
## results (default [code]2[/code]).
##
## Monitoring is controlled by the [code]godot_task/monitor/*[/code] project
## settings. It is intended as a safety net, not as normal control flow.
@abstract
class_name MonitoredCustomCancel extends CustomCancel

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Returns whether this cancel source is deadlocked.[br]
## [br]
## The monitor calls this while the cancel is pending. Return [code]true[/code]
## only when no future event can request it. Consecutive [code]true[/code]
## results (configured by [code]godot_task/monitor/confirm_frames[/code]) cause
## [method CustomCancel.request] to be called.
@abstract
func is_indefinitely_pending() -> bool

#-------------------------------------------------------------------------------

func _init(name: StringName) -> void:
	const AUTOLOAD_CLASS := preload("uid://d4ixdr1hdia5t")

	super(name)

	if not AUTOLOAD_CLASS.has_current():
		AUTOLOAD_CLASS.print_error(&"ADDON_NOT_READY")
		request()
		return

	AUTOLOAD_CLASS \
		.get_current() \
		.monitor_cancel(self)
