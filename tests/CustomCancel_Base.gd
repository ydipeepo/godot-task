class_name CustomCancel_Base extends Test

class TestCancel extends CustomCancel:

	var finalized_count := 0

	static func create(name := &"CustomCancel_Base.TestCancel") -> TestCancel:
		return new(name)

	func _init(name: StringName) -> void:
		super(name)

	func finalize() -> void:
		finalized_count += 1

class DeadlockedCancel extends MonitoredCustomCancel:

	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		return true

	func finalize() -> void:
		finalized_count += 1

class DelayedDeadlockCancel extends MonitoredCustomCancel:

	var checks := 0
	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		checks += 1
		return 3 <= checks

	func finalize() -> void:
		finalized_count += 1

class StableCancel extends MonitoredCustomCancel:

	var checks := 0
	var finalized_count := 0

	func _init(name: StringName) -> void:
		super(name)

	func is_indefinitely_pending() -> bool:
		checks += 1
		return false

	func finalize() -> void:
		finalized_count += 1

class HolderTask extends MonitoredCustomTask:

	var cancel: MonitoredCustomCancel
	var checks := 0
	var finalized_count := 0

	func _init(name: StringName, cancel_: MonitoredCustomCancel) -> void:
		super(name)
		cancel = cancel_

	func is_indefinitely_pending() -> bool:
		checks += 1
		return false

	func finalize() -> void:
		finalized_count += 1

func 状態遷移() -> void:
	var cancel := TestCancel.create()
	var requested_count := [0]
	cancel.requested.connect(func() -> void: requested_count[0] += 1)
	is_false(cancel.is_requested())
	are_equal(&"CustomCancel_Base.TestCancel", cancel.get_name())
	cancel.request()
	is_true(cancel.is_requested())
	are_equal(1, requested_count[0])
	are_equal(1, cancel.finalized_count)
	cancel.request()
	is_true(cancel.is_requested())
	are_equal(1, requested_count[0])
	are_equal(1, cancel.finalized_count)

func 状態遷移_MonitoredCustomCancel_デッドロック() -> void:
	var cancel := DeadlockedCancel.new(&"CustomCancel_Base.DeadlockedCancel")
	is_false(cancel.is_requested())
	await wait_defer_process(10)
	is_true(cancel.is_requested())
	are_equal(1, cancel.finalized_count)

func 状態遷移_MonitoredCustomCancel_遅延デッドロック() -> void:
	var cancel := DelayedDeadlockCancel.new(&"CustomCancel_Base.DelayedDeadlockCancel")
	is_false(cancel.is_requested())
	await wait_defer_process(10)
	is_true(cancel.is_requested())
	are_equal(1, cancel.finalized_count)
	is_true(3 <= cancel.checks)

func 状態遷移_MonitoredCustomCancel_監視継続() -> void:
	var cancel := StableCancel.new(&"CustomCancel_Base.StableCancel")
	is_false(cancel.is_requested())
	await wait_defer_process(10)
	is_false(cancel.is_requested())
	is_true(1 < cancel.checks)
	are_equal(0, cancel.finalized_count)
	cancel.request()
	is_true(cancel.is_requested())
	are_equal(1, cancel.finalized_count)

func 状態遷移_MonitoredCustomCancel_タスク参照あり() -> void:
	var cancel: MonitoredCustomCancel = DelayedDeadlockCancel.new(&"CustomCancel_Base.DelayedDeadlockCancel")
	var weak: WeakRef = weakref(cancel)
	var task := HolderTask.new(&"CustomCancel_Base.HolderTask", cancel)
	cancel = null
	is_not_null(weak.get_ref())
	is_false(weak.get_ref().is_requested())
	await wait_defer_process(10)
	var requested: MonitoredCustomCancel = weak.get_ref() as MonitoredCustomCancel
	if not is_not_null(requested):
		return
	is_true(requested.is_requested())
	are_equal(1, requested.finalized_count)
	is_true(task.is_pending())
	is_true(1 < task.checks)
	are_equal(0, task.finalized_count)
	task.release_cancel()
	is_true(task.is_canceled())
	are_equal(1, task.finalized_count)
