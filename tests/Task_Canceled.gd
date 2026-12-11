class_name Task_Canceled extends Test

func 状態遷移() -> void:
	var task := Task.canceled()
	if not is_not_null(task):
		return
	is_true(task.is_canceled())
	is_null(await task.wait())
	is_true(task.is_canceled())

func 状態遷移_キャンセルあり_即時() -> void:
	var task := Task.canceled()
	if not is_not_null(task):
		return
	is_true(task.is_canceled())
	is_null(await task.wait(Cancel.canceled()))
	is_true(task.is_canceled())

func 状態遷移_キャンセルあり_遅延() -> void:
	var task := Task.canceled()
	if not is_not_null(task):
		return
	is_true(task.is_canceled())
	is_null(await task.wait(Cancel.deferred()))
	is_true(task.is_canceled())

func 状態_キャンセル() -> void:
	var task := Task.canceled()
	is_true(task.is_canceled())
	are_equal(Task.STATE_CANCELED, task.get_state())
	are_equal(&"Task.canceled", task.get_name())
