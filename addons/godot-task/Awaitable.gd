## Represents a value that can be awaited with the [code]await[/code] keyword.
##
## [Task] is the main implementation. To implement a custom awaitable, derive
## from [CustomTask] instead of implementing this interface directly.
##
## The implementation contract of [method wait] is:
## - Return the result when the operation completed.
## - Return [code]null[/code] when the operation was canceled.
## - Leave the object in a settled state (completed or canceled) before returning.
@abstract
class_name Awaitable

#-------------------------------------------------------------------------------
#	METHODS
#-------------------------------------------------------------------------------

## Waits until this [Awaitable] is settled (completed or canceled).[br]
## [br]
## [param cancel] is an optional cancellation source. When it requests
## cancellation while this method is waiting, the wait is interrupted and this
## [Awaitable] is canceled. Pass [code]null[/code] to wait without cancellation.
## [br]
## [br]
## [b]Returns:[/b] The result if completed, or [code]null[/code] if canceled.
## Use [method Task.is_completed] and [method Task.is_canceled] to distinguish
## the two cases when [code]null[/code] is a valid result.
## [br]
## [br]
## [note]This method must be called with the [code]await[/code] keyword.[/note]
@abstract
func wait(cancel: Cancel = null) -> Variant
