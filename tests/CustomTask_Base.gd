class_name CustomTask_Base extends Test

class TestTask extends CustomTask:

	var finalized_count := 0

	static func create(name := &"CustomTask_Base.TestTask") -> TestTask:
		return new(name)

	func _init(name: StringName) -> void:
		super(name)

	func finalize() -> void:
		finalized_count += 1

class DeadlockedTask extends MonitoredCustomTask:

	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		return true

	func finalize() -> void:
		finalized_count += 1

class DelayedDeadlockTask extends MonitoredCustomTask:

	var checks := 0
	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		checks += 1
		return 3 <= checks

	func finalize() -> void:
		finalized_count += 1

class StableTask extends MonitoredCustomTask:

	var checks := 0
	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		checks += 1
		return false

	func finalize() -> void:
		finalized_count += 1

class TransientTask extends MonitoredCustomTask:

	var checks := 0
	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		checks += 1
		return checks == 1

	func finalize() -> void:
		finalized_count += 1

func 状態遷移_完了() -> void:
	var task := TestTask.create()
	is_true(task.is_pending())
	are_equal(&"CustomTask_Base.TestTask", task.get_name())
	are_equal(Task.STATE_PENDING, task.get_state())
	task.release_complete(123)
	is_true(task.is_completed())
	are_equal(Task.STATE_COMPLETED, task.get_state())
	are_equal(123, await task.wait())
	are_equal(1, task.finalized_count)

func 状態遷移_キャンセル() -> void:
	var task := TestTask.create()
	is_true(task.is_pending())
	task.release_cancel()
	is_true(task.is_canceled())
	are_equal(Task.STATE_CANCELED, task.get_state())
	is_null(await task.wait())
	are_equal(1, task.finalized_count)

func 状態遷移_待機_完了() -> void:
	var task := TestTask.create()
	task.release_complete.call_deferred(123)
	are_equal(123, await task.wait())
	is_true(task.is_completed())
	are_equal(1, task.finalized_count)

func 状態遷移_待機_キャンセル() -> void:
	var task := TestTask.create()
	task.release_cancel.call_deferred()
	is_null(await task.wait())
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)

func 状態遷移_キャンセルあり_即時() -> void:
	var task := TestTask.create()
	is_null(await task.wait(Cancel.canceled()))
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)

func 状態遷移_キャンセルあり_遅延() -> void:
	var task := TestTask.create()
	is_null(await task.wait(Cancel.deferred()))
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)

func カスケード_完了() -> void:
	var task := TestTask.create()
	var cascade := task.get_cascade_cancel()
	are_equal(cascade, task.get_cascade_cancel())
	is_false(cascade.is_requested())
	task.release_complete()
	is_true(cascade.is_requested())

func カスケード_キャンセル() -> void:
	var task := TestTask.create()
	var cascade := task.get_cascade_cancel()
	is_false(cascade.is_requested())
	task.release_cancel()
	is_true(cascade.is_requested())

func カスケード_完了後() -> void:
	var task := TestTask.create()
	task.release_complete()
	var cascade := task.get_cascade_cancel()
	is_true(cascade.is_requested())
	are_equal(cascade, task.get_cascade_cancel())

func カスケード_キャンセル後() -> void:
	var task := TestTask.create()
	task.release_cancel()
	var cascade := task.get_cascade_cancel()
	is_true(cascade.is_requested())
	are_equal(cascade, task.get_cascade_cancel())

func カスケード_完了後の子タスク() -> void:
	var parent := TestTask.create()
	parent.release_complete()
	var child := TestTask.create()
	is_null(await child.wait(parent.get_cascade_cancel()))
	is_true(child.is_canceled())
	are_equal(1, child.finalized_count)

func 一時待機_解放() -> void:
	var task := TestTask.create()
	var result := [null]
	var waiter := func() -> void:
		result[0] = await task.temporary_wait(self)
	waiter.call()
	await wait_defer()
	is_true(task.is_pending())
	task.temporary_release(self)
	await wait_defer()
	is_null(result[0])
	are_equal(0, task.finalized_count)
	task.release_cancel()
	are_equal(1, task.finalized_count)

func 一時待機_完了() -> void:
	var task := TestTask.create()
	var result := [null]
	var waiter := func() -> void:
		result[0] = await task.temporary_wait(self)
	waiter.call()
	await wait_defer()
	task.release_complete(123)
	await wait_defer()
	are_equal(123, result[0])
	is_true(task.is_completed())
	are_equal(1, task.finalized_count)

func 状態遷移_MonitoredCustomTask_デッドロック() -> void:
	var task := DeadlockedTask.new(&"CustomTask_Base.DeadlockedTask")
	is_true(task.is_pending())
	await wait_defer_process(10)
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)

func 一時待機_先行解放() -> void:
	var task := TestTask.create()
	task.temporary_release(self)
	task.temporary_release(self)
	is_null(await task.temporary_wait(self))
	is_true(task.is_pending())
	task.release_cancel()
	are_equal(1, task.finalized_count)

func 状態遷移_MonitoredCustomTask_遅延デッドロック() -> void:
	var task := DelayedDeadlockTask.new(&"CustomTask_Base.DelayedDeadlockTask")
	is_true(task.is_pending())
	await wait_defer_process(10)
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)
	is_true(3 <= task.checks)

func 状態遷移_MonitoredCustomTask_監視継続() -> void:
	var task := StableTask.new(&"CustomTask_Base.StableTask")
	is_true(task.is_pending())
	await wait_defer_process(10)
	is_true(task.is_pending())
	is_true(1 < task.checks)
	are_equal(0, task.finalized_count)
	task.release_cancel()
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)

func 状態遷移_MonitoredCustomTask_一過性デッドロック() -> void:
	var task := TransientTask.new(&"CustomTask_Base.TransientTask")
	is_true(task.is_pending())
	await wait_defer_process(10)
	is_true(task.is_pending())
	are_equal(0, task.finalized_count)
	task.release_cancel()
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)
