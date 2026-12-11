[返回 README](../../README.zh_Hant.md)

<a id="godot-task-documentation"></a>

# Godot Task 文件

Godot Task 是一個 GDScript 附加元件，為訊號、協程、計時器、資源載入與 HTTP 請求提供單一的可等待抽象層。它專為偽非同步程式碼設計，否則這類程式碼會需要巢狀回呼。

```gdscript
var result: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_signal_name(self, &"completed"),
	Task.any(
		Task.from_method_name(self, &"load_data"),
		Task.http_get("https://example.com/data.json")),
])
```

<a id="documentation-map"></a>

## 文件導覽

| 文件 | 當你需要……時閱讀 |
| --- | --- |
| [概念](concepts.md) | 了解狀態、取消、INIT 值與監控 |
| [Task 參考](reference-task.md) | 查閱 `Task` 方法、其結果與使用案例 |
| [Cancel 參考](reference-cancel.md) | 查閱 `Cancel` 來源或取消慣用語 |
| [自訂 Task 與 Cancel](reference-custom.md) | 實作你自己的 `Task` 或 `Cancel` |
| [實用範例](recipes.md) | 為具體情境複製模式 |

<a id="requirements-and-installation"></a>

## 需求與安裝

* Godot **4.8** 或更新版本。
* 將 `addons/godot-task` 複製到你的專案中。
* 在 **專案 > 專案設定 > 外掛** 中啟用 **Godot Task**。
* 此外掛會自動新增 `_TaskAutoload` 單例。

<a id="what-the-add-on-gives-you"></a>

## 此外掛提供哪些功能

* `Task`：一個未來才會確定的值，具有 **待處理**、**已完成** 與 **已取消** 狀態。
* `Cancel`：單向的取消請求，可組合、計時，並依訊號引數篩選。
* `CustomTask` / `CustomCancel`：外部事件的擴充點。
* `MonitoredCustomTask` / `MonitoredCustomCancel`：用於回報死結的自訂實作的任務與取消基底類別。
* 組合器：`all`、`all_settled`、`any`、`race`、`count`、`index`。
* 標準來源：方法、繫結方法、訊號、篩選後的訊號、延遲、影格邊界、資源載入與 HTTP 請求。

<a id="five-minute-tour"></a>

## 五分鐘導覽

<a id="await-a-value"></a>

### 等待一個值

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### 等待訊號

結果是包含訊號引數的 `Array`。

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### 等待方法或協程

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### 取消等待

傳入 `Cancel` 會取消等待，**且**會取消任務本身。

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### 組合任務

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## 專案設定

此外掛會在 **專案 > 專案設定** 下定義下列設定：

| 設定 | 預設值 | 用途 |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | 啟用死結監控。 |
| `godot_task/monitor/max_recursion` | `3` | 偵測到死結後的最大後續巡邏次數。`0` 會停用後續巡邏。 |
| `godot_task/monitor/confirm_frames` | `2` | 任務/取消確定前所需的連續 `true` 結果次數。 |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | 結束時取消其餘受監控的物件。 |
| `godot_task/debug/suppress_error_message` | `false` | 抑制此外掛的錯誤訊息。 |
| `godot_task/debug/enable_strict_method_validation` | `false` | 建立任務時驗證方法簽章。 |
| `godot_task/debug/enable_strict_signal_validation` | `false` | 建立取消/任務時驗證訊號篩選器。 |

<a id="license"></a>

## 授權條款

MIT。請參閱 [LICENSE](../../LICENSE)。
