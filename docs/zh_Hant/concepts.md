[返回說明文件索引](index.md)

<a id="concepts"></a>

# 概念

本頁說明此 API 背後的模型。各方法的詳細資料請參閱
[Task 參考](reference-task.md) 與 [Cancel 參考](reference-cancel.md)。

## Awaitable

`Awaitable` 是最小介面：

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` 必須以 `await` 呼叫。它會傳回：

* 當操作**完成**時的結果；
* 當操作**被取消**時的 `null`。

`Task` 是主要實作。請勿直接實作 `Awaitable`；請改為衍生自
[CustomTask](reference-custom.md)。

<a id="task-lifecycle"></a>

## Task 生命週期

```mermaid
stateDiagram-v2
    state "STATE_PENDING" as Pending
    state "STATE_PENDING_WITH_WAITERS" as PendingWithWaiters
    state "STATE_COMPLETED" as Completed
    state "STATE_CANCELED" as Canceled

    [*] --> Pending
    Pending --> PendingWithWaiters: wait()
    PendingWithWaiters --> PendingWithWaiters: more waiters
    Pending --> Completed: complete
    PendingWithWaiters --> Completed: complete
    Pending --> Canceled: cancel
    PendingWithWaiters --> Canceled: cancel
    Completed --> [*]
    Canceled --> [*]
```

`Task` 永遠恰好處於一種狀態：

| 常數 | 值 | 意義 | 終態 |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | 尚無結果，且沒有呼叫者在等待。 | 否 |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | 尚無結果，但至少有一個呼叫者正在 `wait()` 中。 | 否 |
| `Task.STATE_COMPLETED` | 2 | 結果已可用。 | 是 |
| `Task.STATE_CANCELED` | 3 | 沒有結果。 | 是 |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

一旦完成或取消，Task 就不會再改變。在
`await task.wait(...)` 之後，Task 一定處於已完成或已取消狀態。

<a id="reading-the-result"></a>

### 讀取結果

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

已完成的 Task 可能合法地傳回 `null`。當 `null` 是有效結果時，
在等待之後一定要檢查 `is_completed()` / `is_canceled()`。這同樣適用於
`all_settled()`；它傳回的是 `Task` 物件組成的陣列，而不是原始值。

<a id="inspection"></a>

### 檢查

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

請使用 `is_pending()`，而不要手動同時比較兩個 pending 常數。

<a id="cancellation"></a>

## 取消

```mermaid
sequenceDiagram
    participant Caller
    participant Task
    participant Cancel

    Caller->>Task: await task.wait(cancel)
    Task->>Cancel: observe requested
    Cancel-->>Task: requested
    Task->>Task: STATE_CANCELED
    Task-->>Caller: null
```

`Cancel` 是單向請求：

```text
pending -> requested (terminal)
```

這是協作式的。Task 會觀察傳入 `wait()` 的取消：

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

當 Task 處於待處理狀態，而取消請求要求取消時：

1. `wait()` 傳回 `null`。
2. Task 狀態變成 `STATE_CANCELED`。
3. Task 擁有的任何資源都會完成收尾。

若 Task 已經完成，傳入一個已被請求的取消並不會丟棄結果；`wait()` 會立即傳回已儲存的結果。

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### 取消是 Task 的一部分，而不只是等待

取消一次等待就會取消該 Task。這是刻意設計的：已取消的 `Task` 是一個
其他 Task 可觀察的已定案值。這也意味著，Task 的等待被取消後，不應重複使用該 Task。

<a id="combining-cancellation-sources"></a>

### 合併取消來源

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

空的 `Cancel.merged()` 已經處於已請求狀態。只要任何輸入被請求，`Cancel.merged(a, b)` 就會被請求。

<a id="propagating-cancellation-through-a-chain"></a>

### 沿鏈傳播取消

當一個 Task 等待另一個 Task，且父項定案時應停止子項，請使用
`CustomTask.get_cascade_cancel()`：

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

傳回的取消會在父項完成**或**取消時被請求。這可避免在組合中只需要一個分支時，
留下孤立的子項等待。

對於等待另一個 `CustomTask` 的自訂 Task，請使用
`temporary_wait(self)` / `temporary_release(self)`，而不是 `wait()`。請參閱
[自訂 Task 與取消](reference-custom.md)。

<a id="task-sources"></a>

## Task 來源

<a id="completed-canceled-and-never"></a>

### 已完成、已取消與永不

| 工廠方法 | 狀態 | 結果 |
| --- | --- | --- |
| `Task.completed(value)` | 已完成 | `value` |
| `Task.canceled()` | 已取消 | `null` |
| `Task.never()` | 待處理 | 若沒有 `Cancel` 就永不完成 |
| `Task.with_operators()` | 待處理 | 由傳回的可呼叫物件定案 |

`Task.with_operators()` 會傳回 `[task, complete, cancel]`。請只呼叫
`complete` 或 `cancel` 其中一個，且只呼叫一次。

<a id="methods-and-coroutines"></a>

### 方法與協程

`Task.from_method` / `from_method_name` 會呼叫方法，並將其傳回值作為結果。方法可以是協程（在其中使用 `await`）。

如果方法接受一個額外的 `Callable` 作為最後一個引數，Task 會傳入其取消可呼叫物件：

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

綁定變體會將提供的引數加到前面：

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### 訊號

由訊號支援的 Task 會在下一次發射時完成。其結果是訊號引數組成的 `Array`：

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

篩選變體會等待相符的發射：

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* 篩選條件的大小必須與訊號引數數量相符。
* `Task.SKIP` / `Cancel.SKIP` 會符合該引數的任何值。
* 沒有篩選條件時，第一次發射勝出。

<a id="delay-and-frame-boundaries"></a>

### 延遲與幀邊界

| 工廠方法 | 完成時機 | 結果 |
| --- | --- | --- |
| `Task.delay(t)` | 經過 `t` 秒後 | `t` |
| `Task.defer()` | 目前延遲佇列的結尾 | `null` |
| `Task.defer_idle_frame()` | 下一個閒置幀的開始 | process delta |
| `Task.defer_idle()` | 下一個閒置幀的結尾 | process delta |
| `Task.defer_physics_frame()` | 下一個物理幀的開始 | physics delta |
| `Task.defer_physics()` | 下一個物理幀的結尾 | physics delta |

`Task.delay` 使用負的逾時值時會傳回已取消的 Task；使用零則會立即以 `0.0` 完成。
`ignore_pause` 與 `ignore_time_scale` 會轉交給底層的 `SceneTreeTimer`。

<a id="resource-loads-and-http"></a>

### 資源載入與 HTTP

`Task.load` 使用工作執行緒，並以載入的資源完成。
`Task.http_*` 使用 `HTTPRequest`，並以結果字典完成：

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

兩者都會在失敗時取消。像是 `404` 的 HTTP 錯誤狀態碼仍會以回應主體完成；
只有請求失敗與逾時會取消 Task。

<a id="composition-semantics"></a>

## 組合語意

```mermaid
flowchart TD
    Start["Multiple INIT values"] --> NeedAll{"Need every result?"}
    NeedAll -->|Yes| FailFast{"Cancel on first failure?"}
    FailFast -->|Yes| All["Task.all"]
    FailFast -->|No| AllSettled["Task.all_settled"]
    NeedAll -->|No| First{"Only the first completion?"}
    First -->|Yes| Any["Task.any"]
    First -->|No| Race["Task.race"]
    Start -->|"Count or index"| Aggregate["Task.count / Task.index"]
```

### all

當**所有**輸入都完成時完成。結果是依輸入順序排列的 `Array`。
任何輸入取消時取消。空輸入會以 `[]` 完成。

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

當**所有**輸入都定案時完成，無論是已完成或已取消。結果是
`Task` 物件組成的 `Array`。空輸入會以 `[]` 完成。

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

以**第一個完成**的輸入結果完成。所有輸入都取消時取消。空輸入會立即取消。

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

當**任何**輸入定案時完成，包括已取消的輸入。結果是已定案的輸入（以 `Task` 表示），
而不是其原始值。空輸入會永遠保持待處理。

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

與 `any` 的差異：`any` 會等待**已完成**的值，並忽略已取消的輸入，直到全部取消；
`race` 則接受第一個**已定案**的輸入，即使是已取消的輸入。

<a id="count-and-index"></a>

### count 與 index

`count` 會在所有輸入定案後，以已完成的輸入數量完成。
`index` 會以第一個已完成輸入的從零開始的索引完成，並在所有輸入都取消時取消。

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### 空輸入摘要

| 工廠方法 | 空輸入行為 |
| --- | --- |
| `all` | 以 `[]` 完成 |
| `all_settled` | 以 `[]` 完成 |
| `any` | 已取消 |
| `race` | 永遠待處理 |
| `count` | 以 `0` 完成 |
| `index` | 已取消 |
| `Cancel.merged` | 立即被請求 |

<a id="init-normalization"></a>

## INIT 正規化

`Task.from(...)` 會依下列優先順序正規化其引數。較下面的列優先順序較低。

| INIT | 分派 |
| --- | --- |
| `Object, String, Array` | 若方法存在，使用 `from_bound_method_name`；否則若訊號存在，使用 `from_filtered_signal_name` |
| `Object, String` | 若方法存在，使用 `from_method_name`；否則若訊號存在，使用 `from_signal_name` |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | 包裝 Task；已取消的 Task 會變成已取消 |
| `Object` | 若有 `wait()`，使用 `from_method_name(object, &"wait")`；否則使用 `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| 純值 | `completed(value)` |

`Task.then(...)` 使用相同概念，但會分派到對應的 `then_*` 方法。

`Cancel.from(...)` 有其自己的正規化：

| INIT | 分派 |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | 包裝它；已請求的取消會變成已請求 |
| `Object` | `from_signal_name(object, &"completed")` |
| 空 | `canceled()` |
| 其他任何值 | 已請求的取消（並附上錯誤訊息） |

<a id="monitoring-and-deadlocks"></a>

## 監控與死結

```mermaid
flowchart TD
    Frame["Once per frame"] --> Patrol["Patrol monitored objects"]
    Patrol --> Pending{"Still pending?"}
    Pending -->|No| Drop["Remove from patrol"]
    Pending -->|Yes| Check{"is_indefinitely_pending()?"}
    Check -->|No| Reset["Reset strike count"]
    Check -->|Yes| Strike["Increment strike count"]
    Strike --> Confirm{"strikes >= confirm_frames?"}
    Confirm -->|No| Keep["Keep monitoring"]
    Confirm -->|Yes| Settle["Cancel task / request cancel"]
    Settle --> Follow{"Follow-up passes left?"}
    Follow -->|Yes| Patrol
    Follow -->|No| Frame
```

可能永遠等待的自訂 Task 與取消，應衍生自
`MonitoredCustomTask` / `MonitoredCustomCancel`，並實作
`is_indefinitely_pending()`。

附加元件每幀檢查一次處於待處理狀態的受監控物件。只有在
`is_indefinitely_pending()` 於連續 `godot_task/monitor/confirm_frames` 次檢查
（預設為 `2`）都傳回 `true` 後，才會確認發生死結。確認後：

* 受監控的 Task 會透過 `release_cancel()` 取消；
* 受監控的取消會透過 `request()` 請求。

偵測到之後，監控器可在同一幀內執行最多
`godot_task/monitor/max_recursion` 次後續巡查，以定案依賴發生死結之 Task 的 Task。

監控由 `godot_task/monitor/*` 專案設定控制。它是針對錯誤的安全網，而不是正常的控制流程機制。

<a id="errors-and-debug-settings"></a>

## 錯誤與除錯設定

工廠方法會驗證其輸入。發生錯誤時，它們會輸出附加元件訊息
（除非已啟用 `godot_task/debug/suppress_error_message`），並傳回已取消的 Task／取消，而不是擲回例外。

嚴格的方法與訊號驗證可提早拒絕簽章：

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## 內部類別

名稱以底線開頭的類別與檔案（例如
`_Autoload.gd`、`_Completed.gd`、`_From*.gd`）屬於實作細節。
請改用公開的工廠方法與擴充基底。
