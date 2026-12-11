[返回文件索引](index.md)

<a id="custom-tasks-and-cancels"></a>

# 自訂任務與取消

內建工廠涵蓋大多數情況。當外部事件或資源需要自己的型別時，請從這些類別衍生。

| 基底 | 適用時機 |
| --- | --- |
| `CustomTask` | 您需要自訂的 `Task` 實作。 |
| `CustomCancel` | 您需要自訂的取消來源。 |
| `MonitoredCustomTask` | 自訂任務可能會死結，且應被偵測。 |
| `MonitoredCustomCancel` | 自訂取消可能會卡住，且應被偵測。 |

## CustomTask

```mermaid
flowchart LR
    Pending["STATE_PENDING"] -->|"wait()"| Waiting["STATE_PENDING_WITH_WAITERS"]
    Pending -->|"release_complete(result)"| Completed["STATE_COMPLETED"]
    Waiting -->|"release_complete(result)"| Completed
    Pending -->|"release_cancel()"| Canceled["STATE_CANCELED"]
    Waiting -->|"release_cancel()"| Canceled
    Completed -->|"finalize() once"| Done["settled"]
    Canceled -->|"finalize() once"| Done
```

`CustomTask` 實作了 `Task` 的狀態管理。您需要提供：

* 傳遞給建構函式的偵錯名稱；
* 會呼叫 `release_complete(result)` 或 `release_cancel()` 的事件；
* `finalize()` 清理。

```gdscript
class MyTask extends CustomTask:

	func _init() -> void:
		super(&"MyTask")
		release_complete.call_deferred(123)

	func finalize() -> void:
		pass
```

```gdscript
var value: Variant = await MyTask.new().wait()
```

<a id="rules"></a>

### 規則

* 請**恰好呼叫一次** `release_complete` 或 `release_cancel`。
* 任務結束後，`finalize()` 會恰好被呼叫一次。請勿自行呼叫它。
* 在 `finalize()` 中斷開訊號連線並釋放資源。
* `CustomTask` 一開始處於待處理狀態。直到您釋放它，它才會完成。
* 如果您等待另一個 `CustomTask`，請使用 `temporary_wait` / `temporary_release`。
* 如果您等待一般的 `Task`，請傳入 `get_cascade_cancel()` 作為取消。

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

傳回傳遞給 `super(name)` 的名稱。實作 `Task.get_name`。

**使用情境：** 日誌、偵錯器標籤、測試斷言。

### CustomTask.get_state

```gdscript
func get_state() -> int
```

傳回由 `CustomTask` 維護的狀態。

**使用情境：** 需要確切狀態的診斷與記錄。

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

傳回一個共用的取消，當此任務結束時（無論是完成或取消），該取消會被請求。
如果任務已經結束，則傳回的取消來源已經處於請求狀態。

**使用情境**

* 將它傳遞給子 `Task.wait(cancel)`，以便父任務結束時子任務停止。
* 防止組合器與自訂任務中出現孤立的等待。
* 當只需要父任務結果時，停止背景工作。

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

請勿手動請求傳回的取消。

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

等待直到 `release_complete` 或 `release_cancel` 被呼叫。取消請求會透過 `release_cancel` 取消此任務。

**使用情境：** 呼叫端可以像等待內建任務一樣等待自訂任務。

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

儲存結果、轉換為已完成，並喚醒等待者。

**使用情境**

* 當外部操作成功時完成。
* 發佈手動管線的最終值。
* 從自訂事件橋接傳回值。

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

轉換為已取消並喚醒等待者。`wait()` 會傳回 `null`。

**使用情境**

* 讓外部操作失敗。
* 當必要物件消失時中止。
* 實作自訂逾時或驗證失敗。

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

等待另一個 `CustomTask`，但不會在其上註冊呼叫端的取消。請將 `self` 作為 `object` 傳入。

**使用情境**

* 組合自訂任務，而不干擾內層任務的等待者。
* 從多個自訂任務等待共用的任務。
* 使用 `temporary_release` 釋放特定的等待者。

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

每次呼叫都必須搭配 `temporary_release`，通常是在 `finalize()` 中。

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

釋放由 `temporary_wait(object)` 建立的等待。若在 `temporary_wait` 之前發生釋放，該釋放會被記住，因此等待會立即傳回。

**使用情境**

* 取消相依項目，而不取消內層任務。
* 在 `finalize()` 中清理。
* 在其依賴者被丟棄時，讓任務結束。

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

任務結束時會恰好被呼叫一次的清理掛鉤。

**使用情境**

* 中斷訊號連線。
* 釋放工作節點/計時器。
* 釋放 `temporary_wait` 參照。

請勿直接呼叫它。

<a id="complete-example-signal-backed-custom-task"></a>

### 完整範例：以訊號為基礎的自訂任務

```gdscript
class SignalTask extends CustomTask:

	var _object: Object
	var _signal_name: StringName

	func _init(object: Object, signal_name: StringName) -> void:
		super(&"SignalTask")
		_object = object
		_signal_name = signal_name
		_object.connect(_signal_name, _on_signal)

	func _on_signal(...args: Array) -> void:
		release_complete(args)

	func finalize() -> void:
		if is_instance_valid(_object) and _object.is_connected(_signal_name, _on_signal):
			_object.disconnect(_signal_name, _on_signal)
		_object = null
```

<a id="complete-example-composing-custom-tasks"></a>

### 完整範例：組合自訂任務

```gdscript
class ChainTask extends CustomTask:

	var _dependency: CustomTask

	func _init(dependency: CustomTask) -> void:
		super(&"ChainTask")
		_dependency = dependency
		_fork()

	func _fork() -> void:
		var result: Variant = await _dependency.temporary_wait(self)
		if not is_pending():
			return
		if _dependency.is_completed():
			release_complete(result)
		else:
			release_cancel()

	func finalize() -> void:
		_dependency.temporary_release(self)
		_dependency = null
```

## CustomCancel

```mermaid
flowchart LR
    Pending["pending"] -->|"request()"| Requested["requested"]
    Requested -->|"finalize() once"| Done["settled"]
```

`CustomCancel` 實作了 `Cancel` 的狀態管理。您需要提供：

* 傳遞給建構函式的偵錯名稱；
* 會呼叫 `request()` 的事件；
* `finalize()` 清理。

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### 規則

* 事件發生時呼叫 `request()`。後續呼叫會被忽略。
* `requested` 會發出一次。
* 請求之後，`finalize()` 會恰好被呼叫一次。請勿自行呼叫它。
* 在 `finalize()` 中斷開訊號連線並釋放資源。

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

傳回是否已請求取消。

**使用情境：** 在取消後避免開始新工作、在測試中斷言狀態、保護清理作業。

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

傳回傳遞給 `super(name)` 的名稱。

**使用情境：** 日誌、偵錯器標籤、測試斷言。

### CustomCancel.request

```gdscript
func request() -> void
```

請求取消、發出 `requested`，並呼叫一次 `finalize()`。

**使用情境**

* 按鈕或輸入動作請求取消。
* 生命週期物件被釋放。
* 自訂協定收到中止訊息。

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

請求之後會恰好被呼叫一次的清理掛鉤。

**使用情境**

* 中斷來源訊號的連線。
* 釋放計時器或工作物件。
* 清除參照。

請勿直接呼叫它。

<a id="complete-example-custom-cancel-from-a-method"></a>

### 完整範例：從方法建立的自訂取消

```gdscript
class MethodCancel extends CustomCancel:

	var _callback: Callable

	func _init(callback: Callable) -> void:
		super(&"MethodCancel")
		_callback = callback

	func request() -> void:
		_callback.call()
		super.request()

	func finalize() -> void:
		_callback = Callable()
```

## MonitoredCustomTask

`MonitoredCustomTask` 是一種 `CustomTask`，會向附加元件監控器回報死結。當錯誤可能讓任務永遠處於待處理狀態時，請使用它。

```gdscript
class GuardedTask extends MonitoredCustomTask:

	func _init(source: Object) -> void:
		super(&"GuardedTask")
		_source = source

	func is_indefinitely_pending() -> bool:
		return not is_instance_valid(_source)

	func finalize() -> void:
		_source = null

	var _source: Object
```

### MonitoredCustomTask.is_indefinitely_pending

```gdscript
func is_indefinitely_pending() -> bool
```

在任務待處理期間會定期呼叫。只有在未來沒有任何事件能讓它結束時，才傳回 `true`。在 `is_indefinitely_pending()` 於連續 `godot_task/monitor/confirm_frames` 次檢查中都傳回 `true` 後（預設為 `2`），監控器會呼叫 `release_cancel()`。

**使用情境**

* 偵測已釋放的訊號擁有者。
* 偵測遺失的工作物件/連線。
* 偵測狀態機中的不可能狀態。

請勿將它當作一般的逾時邏輯；該用途請使用 `Cancel.timeout`。

## MonitoredCustomCancel

`MonitoredCustomCancel` 是一種會回報死結的 `CustomCancel`。當取消來源已無法觸發時，請從 `is_indefinitely_pending()` 傳回 `true`。在連續 `true` 結果達到設定的次數後（`godot_task/monitor/confirm_frames`，預設為 `2`），監控器會呼叫 `request()`。

```gdscript
class GuardedCancel extends MonitoredCustomCancel:

	func _init(source: Object) -> void:
		super(&"GuardedCancel")
		_source = source

	func is_indefinitely_pending() -> bool:
		return not is_instance_valid(_source)

	func finalize() -> void:
		_source = null

	var _source: Object
```

<a id="checklist-for-custom-implementations"></a>

## 自訂實作檢查清單

1. 在 `_init` 中呼叫 `super(name)`。
2. 恰好完成或取消一次。
3. 實作 `finalize()`。
4. 中斷您所連接的訊號。
5. 對一般的 `Task` 子項使用 `get_cascade_cancel()`。
6. 對 `CustomTask` 子項使用 `temporary_wait` / `temporary_release`。
7. 如果可能永遠等待，請從受監控的變體衍生，並在連續檢查中讓 `is_indefinitely_pending()` 保持為 true。
8. 為完成、取消與清理路徑新增測試。
