class_name Task_Defer extends Test

func 状態遷移() -> void:
	var task := Task.defer()
	if not is_not_null(task):
		return
	is_true(task.is_pending())
	is_null(await task.wait())
	is_true(task.is_completed())

func 状態遷移_キャンセルあり_即時() -> void:
	var task := Task.defer()
	if not is_not_null(task):
		return
	is_true(task.is_pending())
	is_null(await task.wait(Cancel.canceled()))
	is_true(task.is_canceled())

func 状態遷移_キャンセルあり_遅延() -> void:
	var task := Task.defer()
	if not is_not_null(task):
		return
	is_true(task.is_pending())
	is_null(await task.wait(Cancel.deferred()))
	is_true(task.is_completed())

func 状態遷移_wait_defer() -> void:
	is_null(await Task.wait_defer())

func 状態遷移_wait_defer_キャンセルあり_即時() -> void:
	is_null(await Task.wait_defer(Cancel.canceled()))

func 状態遷移_wait_defer_キャンセルあり_遅延() -> void:
	is_null(await Task.wait_defer(Cancel.deferred()))

func 名前() -> void:
	are_equal(&"Task.defer", Task.defer().get_name())
