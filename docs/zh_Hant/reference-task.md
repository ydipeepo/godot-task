[回到文件索引](index.md)

<a id="task-reference"></a>

# Task 參考

`Task` 是一種 `Awaitable`，代表一個未來才決定的值，並帶有協作式取消來源。請參閱[概念](concepts.md)以了解狀態模型。

```gdscript
var result: Variant = await task.wait(cancel)
```

在 `wait()` 返回後，任務一律處於已完成或已取消狀態。已完成的任務會返回其結果；已取消的任務會返回 `null`。

<a id="constants"></a>

## 常數

| 常數 | 用途 |
| --- | --- |
| `Task.STATE_PENDING` | 待處理，沒有等待者。 |
| `Task.STATE_PENDING_WITH_WAITERS` | 待處理，至少有一個等待者。 |
| `Task.STATE_COMPLETED` | 已完成；結果可用。 |
| `Task.STATE_CANCELED` | 已取消；沒有結果。 |
| `Task.SKIP` | 用於過濾訊號引數的萬用字元。 |

<a id="method-index"></a>

## 方法索引

| 方法 | 返回 | 典型使用案例 |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | 包裝已知值。 |
| [canceled](#taskcanceled) | `Task` | 表示失敗或立即取消。 |
| [never](#tasknever) | `Task` | 讓分支保持待處理，直到取消到達。 |
| [with_operators](#taskwith_operators) | `Array` | 橋接回呼／手動完成。 |
| [from_method_name](#taskfrom_method_name) | `Task` | 依名稱等待方法或協程。 |
| [from_method](#taskfrom_method) | `Task` | 等待 `Callable` 或 lambda。 |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | 等待帶有固定引數的具名方法。 |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | 同上，但引數放在陣列中。 |
| [from_bound_method](#taskfrom_bound_method) | `Task` | 等待帶有固定引數的可呼叫物件。 |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | 同上，但引數放在陣列中。 |
| [from_signal_name](#taskfrom_signal_name) | `Task` | 等待具名訊號。 |
| [from_signal](#taskfrom_signal) | `Task` | 等待 `Signal` 值。 |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | 等待符合條件的訊號發射。 |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | 同上，但過濾條件放在陣列中。 |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | 等待符合條件的 `Signal`。 |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | 同上，但過濾條件放在陣列中。 |
| [from](#taskfrom) | `Task` | 將動態 INIT 值正規化。 |
| [from_v](#taskfrom_v) | `Task` | 同上，但 INIT 放在陣列中。 |
| [then_method_name](#taskthen_method_name) | `Task` | 以具名方法繼續。 |
| [then_method](#taskthen_method) | `Task` | 以可呼叫物件繼續。 |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | 以綁定的具名方法繼續。 |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | 同上，但引數放在陣列中。 |
| [then_bound_method](#taskthen_bound_method) | `Task` | 以綁定的可呼叫物件繼續。 |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | 同上，但引數放在陣列中。 |
| [then](#taskthen) | `Task` | 將動態續接正規化。 |
| [then_v](#taskthen_v) | `Task` | 同上，但續接放在陣列中。 |
| [all](#taskall) | `Task` | 等待所有結果。 |
| [all_v](#taskall_v) | `Task` | 同上，但使用陣列。 |
| [all_settled](#taskall_settled) | `Task` | 等待所有最終結果。 |
| [all_settled_v](#taskall_settled_v) | `Task` | 同上，但使用陣列。 |
| [any](#taskany) | `Task` | 等待第一個完成的結果。 |
| [any_v](#taskany_v) | `Task` | 同上，但使用陣列。 |
| [race](#taskrace) | `Task` | 等待第一個進入最終狀態的任務。 |
| [race_v](#taskrace_v) | `Task` | 同上，但使用陣列。 |
| [count](#taskcount) | `Task` | 計算已完成的輸入數量。 |
| [count_v](#taskcount_v) | `Task` | 同上，但使用陣列。 |
| [index](#taskindex) | `Task` | 第一個完成輸入的索引。 |
| [index_v](#taskindex_v) | `Task` | 同上，但使用陣列。 |
| [delay](#taskdelay) | `Task` | 睡眠指定秒數。 |
| [defer](#taskdefer) | `Task` | 在延遲佇列結束時恢復。 |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | 在下一個閒置幀開始時恢復。 |
| [defer_idle](#taskdefer_idle) | `Task` | 在下一個閒置幀結束時恢復。 |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | 在下一個物理幀開始時恢復。 |
| [defer_physics](#taskdefer_physics) | `Task` | 在下一個物理幀結束時恢復。 |
| [unwrap](#taskunwrap) | `Task` | 攤平巢狀可等待結果。 |
| [load](#taskload) | `Task` | 在工作執行緒上載入資源。 |
| [http_get](#taskhttp_get) | `Task` | HTTP GET。 |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD。 |
| [http_post](#taskhttp_post) | `Task` | HTTP POST。 |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT。 |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE。 |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS。 |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH。 |
| [wait_all_v](#taskwait_all_v) | `Variant` | 以單次呼叫等待 `all_v`。 |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | 以單次呼叫等待 `all_settled_v`。 |
| [wait_any_v](#taskwait_any_v) | `Variant` | 以單次呼叫等待 `any_v`。 |
| [wait_race_v](#taskwait_race_v) | `Variant` | 以單次呼叫等待 `race_v`。 |
| [wait_count_v](#taskwait_count_v) | `Variant` | 以單次呼叫等待 `count_v`。 |
| [wait_index_v](#taskwait_index_v) | `Variant` | 以單次呼叫等待 `index_v`。 |
| [wait_delay](#taskwait_delay) | `Variant` | 以單次呼叫等待 `delay`。 |
| [wait_defer](#taskwait_defer) | `Variant` | 以單次呼叫等待 `defer`。 |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | 以單次呼叫等待 `defer_idle_frame`。 |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | 以單次呼叫等待 `defer_idle`。 |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | 以單次呼叫等待 `defer_physics_frame`。 |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | 以單次呼叫等待 `defer_physics`。 |
| [wait](#taskwait) | `Variant` | 等待此任務。 |
| [is_pending](#taskis_pending) | `bool` | 測試待處理狀態。 |
| [is_completed](#taskis_completed) | `bool` | 測試已完成狀態。 |
| [is_canceled](#taskis_canceled) | `bool` | 測試已取消狀態。 |
| [get_state](#taskget_state) | `int` | 讀取確切的狀態常數。 |
| [get_name](#taskget_name) | `StringName` | 讀取除錯名稱。 |

<a id="creation"></a>

## 建立

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

建立一個已完成的任務。

**使用案例**

* 從原本會返回 `Task` 的函式中返回同步值。
* 作為 `then` 鏈的起始值。
* 提供預設值或後備值。
* 撰寫不需要等待的測試。

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

建立一個已取消的任務。`wait()` 會返回 `null`。

**使用案例**

* 表示驗證失敗或操作無法使用。
* 讓鏈短路。
* 測試取消路徑。

```gdscript
func get_user(id: int) -> Task:
	if id <= 0:
		return Task.canceled()
	return Task.from_method_name(self, &"fetch_user").then_bound_method_name(self, &"parse_user", id)
```

### Task.never

```gdscript
static func never() -> Task
```

建立一個永遠不會自行完成的任務。

**使用案例**

* 讓分支保持待處理，直到另一個來源取消它。
* 測試逾時與取消行為。
* 在組合中保留一個預留位置。

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

返回 `[task, complete: Callable, cancel: Callable]`。

**使用案例**

* 包裝透過回呼回報完成的 API。
* 讓編輯器工具手動完成任務。
* 在不建立類別的情況下建立自訂事件橋接。

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

請只呼叫 `complete` / `cancel` 其中之一，且僅呼叫一次。

<a id="methods-and-callables"></a>

## 方法與可呼叫物件

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

呼叫具名方法，並將其返回值作為結果。若方法多帶一個 `Callable` 引數，則會收到任務的取消可呼叫物件。

**使用案例**

* 包裝既有的協程，例如 `load_level()`。
* 遵循 `wait()` 方法的常見慣例（預設名稱）。
* 將長時間執行的方法轉換為可組合的值。

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

直接呼叫 `Callable`。

**使用案例**

* 使用行內 lambda。
* 包裝儲存在變數中的可呼叫物件。
* 當可呼叫物件已攜帶物件參考時，避免額外保留物件參考。

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

呼叫具名方法，並在前面附加引數。

**使用案例**

* 重用具參數的方法。
* 部分應用（`load("a")`、`load("b")`）。
* 在組合中讓呼叫端保持簡短。

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

用於引數陣列的非可變引數（non-vararg）變體。當引數是動態建立時使用。

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

呼叫可呼叫物件，並在前面附加引數。

**使用案例**

* 將接收者與引數綁定到 lambda。
* 將一般可呼叫物件轉換為無引數操作。

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

用於引數陣列的非可變引數變體。

<a id="signals"></a>

## 訊號

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

等待具名訊號的下一次發射。結果是訊號引數組成的 `Array`。

**使用案例**

* 等待一次性通知。
* 等待 UI／動畫／音訊完成訊號。
* 遵循 `completed` 訊號慣例（預設名稱）。

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

等待 `Signal` 值。

**使用案例**

* 呼叫端已經有訊號物件。
* 透過通用 API 傳遞訊號。

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

等待引數符合過濾條件的訊號發射。

**使用案例**

* 等待特定實體 ID。
* 等待特定狀態轉換。
* 忽略不相關的發射。

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

用於過濾陣列的非可變引數變體。

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

接受 `Signal` 值的過濾變體。

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

用於過濾陣列的非可變引數變體。

<a id="normalization"></a>

## 正規化

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

將動態 INIT 值正規化為任務。請參閱 [INIT 表](concepts.md#init-normalization)。

**使用案例**

* 建立可接受值、可呼叫物件、訊號或任務的通用 API。
* 將設定反序列化為任務來源。
* 支援外掛提供的任務描述。

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

`from` 的非可變引數變體。

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## 續接

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

在此任務完成後執行具名方法。

**使用案例**

* 循序管線：載入 → 解析 → 套用。
* 在不巢狀 await 的情況下後處理結果。
* 讓每個步驟都是具名方法。

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

如果此任務被取消，則不會呼叫續接，且返回的任務會是已取消狀態。

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

在此任務完成後執行可呼叫物件。

**使用案例**

* 行內轉換。
* 將結果轉換成另一種形式。
* 啟動需要前一個結果的協程。

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

在完成後執行帶有前置引數的具名方法。

**使用案例**

* 重用具參數的後處理方法。
* 將設定傳遞到下一個步驟。

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

用於引數陣列的非可變引數變體。

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

在完成後執行帶有前置引數的可呼叫物件。

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

用於引數陣列的非可變引數變體。

### Task.then

```gdscript
func then(...init: Array) -> Task
```

將動態續接正規化。它接受值、任務、具有 `wait()` 方法的物件、可呼叫物件或複合描述。

**使用案例**

* 從資料建構管線。
* 在不需要任何工作時以單純值繼續。
* 分派到適當的 `then_*` 變體。

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

`then` 的非可變引數變體。

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## 組合器

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

等待所有輸入完成。結果：依輸入順序排列的結果 `Array`。任一輸入取消時即取消。空輸入會以 `[]` 完成。

**使用案例**

* 平行執行獨立工作。
* 在進入場景前載入多個資源。
* 收集來自多個服務的結果。

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
])
```

### Task.all_v

```gdscript
static func all_v(init_array: Array) -> Task
```

`all` 的非可變引數變體。

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

等待所有輸入進入最終狀態，無論是已完成或已取消。結果：`Task` 物件組成的 `Array`。不會因為輸入而取消。

**使用案例**

* 即使某些步驟失敗，仍執行所有清理或驗證步驟。
* 回報每個項目的成功／失敗。
* 在不中止批次的情況下檢查失敗。

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

`all_settled` 的非可變引數變體。

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

以第一個**已完成**輸入的結果完成。所有輸入都取消時即取消。空輸入會取消。

**使用案例**

* 採用最快的成功回應。
* 嘗試多個鏡像或快取。
* 等待數個替代訊號中的一個。

```gdscript
var result: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data"),
	Task.http_get("https://backup.example/data"),
])
```

### Task.any_v

```gdscript
static func any_v(init_array: Array) -> Task
```

`any` 的非可變引數變體。

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

當第一個輸入**進入最終狀態**時完成，即使該輸入已被取消。結果是進入最終狀態的輸入，型別為 `Task`。空輸入會永遠保持待處理。

**使用案例**

* 偵測哪個操作最先完成，包括失敗。
* 實作最先完成模式，其中失敗也是一種資訊。
* 當待處理的空 race 必須有界時，可搭配 `Cancel.timeout`。

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
elif winner.is_canceled():
	print("first operation failed")
```

### Task.race_v

```gdscript
static func race_v(init_array: Array) -> Task
```

`race` 的非可變引數變體。

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

等待所有輸入進入最終狀態，並返回已完成輸入的數量。

**使用案例**

* 回報 N 個操作中有多少個成功。
* 為部分成功評分。
* 彙總批次結果，而不保留每個任務。

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

`count` 的非可變引數變體。

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

以第一個已完成輸入的零起始索引完成。所有輸入都取消時即取消。空輸入會取消。

**使用案例**

* 得知哪個替代項目成功。
* 依位置選擇符合的資源或端點。
* 診斷哪個訊號最先觸發。

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

`index` 的非可變引數變體。

<a id="timing"></a>

## 計時

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

等待 `timeout` 秒。結果是 `timeout`。負的逾時會取消；零會立即以 `0.0` 完成。

**使用案例**

* 節奏控制：冷卻、動畫延遲、重試退避。
* 使用 `Task.any` 在逾時後提供後備結果。
* 使用 `Cancel.timeout` 取消被等待的任務本身。
* 在繼續管線前延遲。

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

在目前延遲呼叫佇列結束時完成。結果：`null`。

**使用案例**

* 讓目前的訊號／回呼先完成再繼續。
* 避免在容器被修改時重新進入。
* 將長時間的同步迴圈拆成多個回合。

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

在下一個閒置幀開始時完成。結果：process delta。

**使用案例**

* 等待一個已渲染的幀。
* 與由 `_process` 驅動的視覺效果同步。
* 在測試中進行計時量測。

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

在下一個閒置幀結束時完成。結果：process delta。

**使用案例**

* 等待該幀的所有閒置處理執行完畢。
* 將工作延後到版面配置／動畫更新穩定後。

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

在下一個物理幀開始時完成。結果：physics delta。

**使用案例**

* 與物理處理同步。
* 量測物理幀計時。

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

在下一個物理幀結束時完成。結果：physics delta。

**使用案例**

* 在繼續前等待物理求解完成。
* 將變更延後到物理回呼之後。

<a id="results"></a>

## 結果

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

解開巢狀的 `Awaitable` 結果。`0` 會包裝目前任務而不解開；負的深度會取消。

**使用案例**

* 方法返回 `Task`，而呼叫端想要其值。
* 攤平巢狀組合。
* 將異質 API 正規化。

```gdscript
var value: Variant = await Task
	.completed(Task.completed(123))
	.unwrap()
	.wait()
```

## I/O

### Task.load

```gdscript
static func load(resource_path: String, resource_type: StringName, cache_mode := ResourceLoader.CACHE_MODE_IGNORE) -> Task
```

在工作執行緒上載入資源。成功時以資源完成；發生錯誤時取消。

**使用案例**

* 載入場景／資源而不阻塞主執行緒。
* 使用 `all` 平行載入多個資源。
* 在轉場前預先載入資產。

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

HTTP 工廠方法共用相同的結果格式：

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

負的逾時會取消；`0` 表示沒有逾時。錯誤狀態碼（例如 `404`）仍會以回應完成；只有請求失敗與逾時會取消。

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**使用案例：** 擷取 JSON／API 資料、輪詢端點、下載檔案。

```gdscript
var response: Variant = await Task.http_get("https://example.com/api", [], 5.0).wait()
if response.status_code != 200:
	push_warning(response.body.get_string_from_utf8())
else:
	var data: Variant = JSON.parse_string(response.body.get_string_from_utf8())
```

### Task.http_head

```gdscript
static func http_head(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**使用案例：** 檢查資源是否存在、讀取標頭而不下載主體。

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用案例：** 提交表單、建立資源、傳送 JSON（`body` 為字串）。

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用案例：** 取代資源、上傳完整文件。

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用案例：** 移除資源、隨刪除請求傳送主體。

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用案例：** 探索允許的方法（CORS 風格預檢）、檢查 API 能力。

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**使用案例：** 部分更新資源、傳送最小變更文件。

<a id="wait-helpers"></a>

## 等待輔助方法

這些方法會建立任務並在單次呼叫中等待它。每個方法都接受一個可選的 `cancel: Cancel` 作為最後引數。當後續不需要檢查任務時使用它們；當需要 `is_completed()` / `is_canceled()` 時，請明確建立任務。

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `all_v`。返回結果陣列；若取消則返回 `null`。

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `all_settled_v`。返回任務陣列；若取消則返回 `null`。

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `any_v`。返回第一個完成的結果；若取消則返回 `null`。

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `race_v`。返回第一個進入最終狀態的任務；若外層等待被取消則返回 `null`。

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `count_v`。返回完成數量；若取消則返回 `null`。

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

等待 `index_v`。返回第一個完成的索引；若取消則返回 `null`。

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

等待 `delay`。返回延遲值；若取消則返回 `null`。

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

等待 `defer`。無論完成或取消都會返回 `null`；若需要區分，請直接使用 `Task.defer()`。

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

等待 `defer_idle_frame`。返回 process delta；若取消則返回 `null`。

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

等待 `defer_idle`。返回 process delta；若取消則返回 `null`。

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

等待 `defer_physics_frame`。返回 physics delta；若取消則返回 `null`。

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

等待 `defer_physics`。返回 physics delta；若取消則返回 `null`。

<a id="inspection"></a>

## 檢查

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

等待任務進入最終狀態。返回結果；若取消則返回 `null`。

**使用案例**

* 讀取訊號／方法結果。
* 接合組合。
* 套用逾時或外部取消。

必須與 `await` 一起使用。如果任務已進入最終狀態，則會立即返回。

### Task.is_pending

```gdscript
func is_pending() -> bool
```

當既未完成也未取消時為 `true`。

**使用案例**

* 避免開始重複工作。
* 判斷任務是否仍需要取消來源。
* 在測試中斷言初始狀態。

### Task.is_completed

```gdscript
func is_completed() -> bool
```

當結果可用時為 `true`。

**使用案例**

* 區分已完成的 `null` 結果與取消。
* 在喚醒後檢查任務。
* 驗證批次結果。

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

當任務被取消時為 `true`。

**使用案例**

* 回報逾時／失敗。
* 分支清理邏輯。
* 在測試中斷言取消。

### Task.get_state

```gdscript
func get_state() -> int
```

返回其中一個 `Task.STATE_*` 常數。

**使用案例**

* 記錄與診斷。
* 區分兩種待處理狀態。
* 序列化狀態的通訊協定程式碼。

### Task.get_name

```gdscript
func get_name() -> StringName
```

返回除錯名稱，例如 `&"Task.delay"`。名稱不具唯一性。

**使用案例**

* 記錄訊息。
* 除錯器標籤。
* 測試斷言。
