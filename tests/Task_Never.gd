class_name Task_Never extends Test

func 状態遷移() -> void:
	var task := Task.never()
	if not is_not_null(task):
		return
	is_true(task.is_pending())

func 状態遷移_キャンセルあり_即時() -> void:
	var task := Task.never()
	if not is_not_null(task):
		return
	is_true(task.is_pending())
	is_null(await task.wait(Cancel.canceled()))
	is_true(task.is_canceled())

func 状態遷移_キャンセルあり_遅延() -> void:
	var task := Task.never()
	if not is_not_null(task):
		return
	is_true(task.is_pending())
	is_null(await task.wait(Cancel.deferred()))
	is_true(task.is_canceled())

func 状態_未決定() -> void:
	var task := Task.never()
	is_true(task.is_pending())
	are_equal(Task.STATE_PENDING, task.get_state())
	are_equal(&"Task.never", task.get_name())
