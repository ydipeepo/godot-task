[返回文件索引](index.md)

<a id="cancel-reference"></a>

# Cancel 參考

`Cancel` 是單向取消請求。它一開始為待處理狀態，會變成已請求一次，且永不返回待處理狀態。

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

取消語意請參閱 [Concepts](concepts.md#cancellation)。

<a id="members"></a>

## 成員

### Cancel.SKIP

用於篩選訊號引數的萬用字元值。

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

當請求取消時，會恰好發出一次。若請求可能已經發生，請優先使用 `is_requested()`。

**使用案例**

* 當取消來源觸發時立即執行清理。
* 更新 UI（啟用/停用按鈕）。
* 將 `Cancel` 橋接到另一個系統。

<a id="method-index"></a>

## 方法索引

| 方法 | 回傳 | 典型使用案例 |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | 已請求的來源。 |
| [with_operators](#cancelwith_operators) | `Array` | 手動/外部取消。 |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | 具名訊號觸發時取消。 |
| [from_signal](#cancelfrom_signal) | `Cancel` | 當 `Signal` 觸發時取消。 |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | 符合條件的發出時取消。 |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | 同上，篩選條件置於陣列中。 |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | 用於 `Signal` 的篩選版本。 |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | 同上，篩選條件置於陣列中。 |
| [from](#cancelfrom) | `Cancel` | 正規化動態 INIT 值。 |
| [from_v](#cancelfrom_v) | `Cancel` | 同上，使用 INIT 陣列。 |
| [timeout](#canceltimeout) | `Cancel` | 期限。 |
| [deferred](#canceldeferred) | `Cancel` | 在目前影格結束時取消。 |
| [merged](#cancelmerged) | `Cancel` | 合併取消來源。 |
| [merged_v](#cancelmerged_v) | `Cancel` | 同上，使用陣列。 |
| [is_requested](#cancelis_requested) | `bool` | 讀取取消狀態。 |
| [get_name](#cancelget_name) | `StringName` | 除錯名稱。 |

<a id="creation"></a>

## 建立

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

建立一個已請求的取消。

**使用案例**

* 表示立即中止。
* 短路一個會回傳 `Cancel` 的方法。
* 測試取消路徑。

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

回傳 `[cancel, request: Callable]`。

**使用案例**

* 橋接非訊號事件（方法呼叫、UI 動作）。
* 讓編輯器工具手動請求取消。
* 在沒有類別的情況下建立自訂取消。

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

呼叫 `request` 一次。之後的呼叫會被忽略。

<a id="signal-sources"></a>

## 訊號來源

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

當具名訊號觸發時請求取消。

**使用案例**

* 當節點離開場景樹或對話框關閉時取消任務。
* 使用既有的 `completed` 訊號（預設名稱）。
* 將長時間執行的等待綁定到生命週期訊號。

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

當 `Signal` 觸發時請求取消。

**使用案例**

* 呼叫端已經有訊號物件。
* 透過通用 API 轉送訊號。

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

在符合條件的訊號發出時請求取消。

**使用案例**

* 僅在特定項目被移除時取消。
* 忽略無關的狀態變更。
* 依 id 篩選，其餘使用 `Cancel.SKIP`。

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

用於篩選陣列的非 vararg 版本。

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

接受 `Signal` 值的篩選版本。

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

用於篩選陣列的非 vararg 版本。

<a id="normalization"></a>

## 正規化

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

將動態 INIT 值正規化為取消。請參閱 [Cancel INIT 表](concepts.md#init-normalization)。

**使用案例**

* 建立通用取消 API。
* 接受訊號、物件、取消或任務描述。
* 支援外掛提供的取消來源。

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

非 vararg 版本。傳入 `from` 原本會接收的引數陣列：

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## 時序與組合

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

在 `timeout_` 秒後請求取消。值為 `0` 或更小會立即請求。

**使用案例**

* 為網路請求或長時間等待設定上限。
* 實作重試期限。
* 防止自訂任務卡住。

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

在目前影格結束時請求取消。

**使用案例**

* 在目前回呼完成後取消。
* 避免在容器正在被修改時取消。
* 測試「一輪後取消」行為。

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

當任一輸入請求時請求。空的 `merged()` 已處於已請求狀態。

**使用案例**

* 組合逾時、UI 取消按鈕與生命週期訊號。
* 讓多個系統停止同一個任務。
* 集中管理某個畫面的取消來源。

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"),
	Cancel.from_signal_name(self, &"tree_exiting"))
```

### Cancel.merged_v

```gdscript
static func merged_v(init_array: Array) -> Cancel
```

用於 INIT 值陣列的非 vararg 版本。

<a id="inspection"></a>

## 檢查

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

一旦請求取消便為 `true`。永不回到 `false`。

**使用案例**

* 檢查清理是否已執行。
* 避免在取消後排程更多工作。
* 在測試中斷言狀態。

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

回傳除錯名稱，例如 `&"Cancel.timeout"`。名稱不唯一。

**使用案例**

* 記錄日誌。
* 除錯器標籤。
* 測試斷言。
