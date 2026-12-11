## [CustomTask] that reports deadlocks to the add-on monitor.
##
## Derive from [MonitoredCustomTask] instead of [CustomTask] when a custom task
## can wait forever by mistake. Implement [method is_indefinitely_pending] to
## describe the deadlock condition. The monitor checks pending instances once
## per frame and cancels the task after
## [code]godot_task/monitor/confirm_frames[/code] consecutive [code]true[/code]
## results (default [code]2[/code]).
##
## Monitoring is controlled by the [code]godot_task/monitor/*[/code] project
## settings. It is intended as a safety net, not as normal control flow.
@abstract
class_name MonitoredCustomTask extends CustomTask

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Returns whether this task is deadlocked.[br]
## [br]
## The monitor calls this while the task is pending. Return [code]true[/code]
## only when no future event can settle the task. Consecutive [code]true[/code]
## results (configured by [code]godot_task/monitor/confirm_frames[/code]) cause
## the task to be canceled.
@abstract
func is_indefinitely_pending() -> bool

#-------------------------------------------------------------------------------

func _init(name: StringName) -> void:
	const AUTOLOAD_CLASS := preload("uid://d4ixdr1hdia5t")

	super(name)

	if not AUTOLOAD_CLASS.has_current():
		AUTOLOAD_CLASS.print_error(&"ADDON_NOT_READY")
		release_cancel()
		return

	AUTOLOAD_CLASS \
		.get_current() \
		.monitor_task(self)
