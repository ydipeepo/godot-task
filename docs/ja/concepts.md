[ドキュメント索引に戻る](index.md)

<a id="concepts"></a>

# 概念

このページでは API の背後にあるモデルを説明します。メソッドごとの詳細は
[Task リファレンス](reference-task.md) と [Cancel リファレンス](reference-cancel.md) を参照してください。

## Awaitable

`Awaitable` は最小限のインターフェースです:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` は `await` とともに呼び出す必要があります。戻り値は次のとおりです:

* 操作が **完了** したときの結果。
* 操作が **キャンセル** されたときの `null`。

`Task` は主要な実装です。`Awaitable` を直接実装しないでください。代わりに
[CustomTask](reference-custom.md) から派生してください。

<a id="task-lifecycle"></a>

## Task のライフサイクル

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

`Task` は常に正確に 1 つの状態にあります:

| 定数 | 値 | 意味 | 終端 |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | まだ結果がなく、待機中の呼び出し元もありません。 | いいえ |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | まだ結果がなく、少なくとも 1 つの呼び出し元が `wait()` 内で待機しています。 | いいえ |
| `Task.STATE_COMPLETED` | 2 | 結果が利用可能です。 | はい |
| `Task.STATE_CANCELED` | 3 | 結果がありません。 | はい |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

一度完了またはキャンセルされると、タスクが再び変化することはありません。
`await task.wait(...)` の後、タスクは常に完了またはキャンセルのいずれかです。

<a id="reading-the-result"></a>

### 結果の読み取り

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

完了したタスクが正当に `null` を返す場合があります。`null` が有効な結果である場合は、
await 後に常に `is_completed()` / `is_canceled()` を確認してください。同じことは
`all_settled()` にも当てはまり、これは生の値ではなく `Task` オブジェクトの配列を返します。

<a id="inspection"></a>

### 状態の確認

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

手動で両方の pending 定数と比較する代わりに、`is_pending()` を使用してください。

<a id="cancellation"></a>

## キャンセル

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

`Cancel` は一方向のリクエストです:

```text
pending -> requested (terminal)
```

これは協調的です。タスクは `wait()` に渡されたキャンセルを監視します:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

タスクが保留中の間にキャンセルがキャンセルを要求すると:

1. `wait()` は `null` を返します。
2. タスクの状態は `STATE_CANCELED` になります。
3. タスクが所有するリソースはすべてファイナライズされます。

タスクがすでに完了している場合、すでに要求済みのキャンセルを渡しても
結果は破棄されません。`wait()` は保存された結果を直ちに返します。

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### キャンセルは待機だけでなくタスクの一部です

待機をキャンセルするとタスクがキャンセルされます。これは意図的な動作です。キャンセルされた `Task` は、
他のタスクが監視できる確定済みの値だからです。また、これは待機がキャンセルされた後にタスクを
再利用すべきではないことも意味します。

<a id="combining-cancellation-sources"></a>

### キャンセルソースの結合

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

空の `Cancel.merged()` はすでに要求済みです。`Cancel.merged(a, b)` は、
いずれかの入力が要求されるとすぐに要求されます。

<a id="propagating-cancellation-through-a-chain"></a>

### チェーンを通じたキャンセルの伝播

タスクが別のタスクを await し、親が確定したときに子を停止する必要がある場合は、
`CustomTask.get_cascade_cancel()` を使用してください:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

返されたキャンセルは、親が完了 **または** キャンセルしたときに要求されます。これは、
合成の 1 つの分岐のみが必要な場合に、子の待機が孤立するのを防ぎます。

別の `CustomTask` を待機するカスタムタスクでは、`wait()` の代わりに
`temporary_wait(self)` / `temporary_release(self)` を使用してください。詳細は
[カスタムタスクとキャンセル](reference-custom.md) を参照してください。

<a id="task-sources"></a>

## Task のソース

<a id="completed-canceled-and-never"></a>

### 完了、キャンセル、および never

| ファクトリ | 状態 | 結果 |
| --- | --- | --- |
| `Task.completed(value)` | 完了 | `value` |
| `Task.canceled()` | キャンセル | `null` |
| `Task.never()` | 保留中 | `Cancel` なしでは完了しません |
| `Task.with_operators()` | 保留中 | 返された callable によって確定されます |

`Task.with_operators()` は `[task, complete, cancel]` を返します。`complete` または
`cancel` のいずれか一方を正確に 1 回だけ呼び出してください。

<a id="methods-and-coroutines"></a>

### メソッドとコルーチン

`Task.from_method` / `from_method_name` はメソッドを呼び出し、その戻り値を
結果として使用します。メソッドはコルーチンでもかまいません（内部で `await` を使用します）。

メソッドが最後の引数として追加の `Callable` を 1 つ受け取る場合、タスクは
そのキャンセル callable を渡します:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

バインド版は指定された引数を先頭に追加します:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### シグナル

シグナルに基づくタスクは、次の発火時に完了します。その結果はシグナル引数の
`Array` です:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

フィルタ付きバリアントは一致する発火を待機します:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* フィルタのサイズはシグナルの引数数と一致している必要があります。
* `Task.SKIP` / `Cancel.SKIP` はその引数の任意の値に一致します。
* フィルタがない場合、最初の発火が優先されます。

<a id="delay-and-frame-boundaries"></a>

### 遅延とフレーム境界

| ファクトリ | 完了するタイミング | 結果 |
| --- | --- | --- |
| `Task.delay(t)` | `t` 秒後 | `t` |
| `Task.defer()` | 現在の deferred キューの終了時 | `null` |
| `Task.defer_idle_frame()` | 次の idle フレームの開始時 | process delta |
| `Task.defer_idle()` | 次の idle フレームの終了時 | process delta |
| `Task.defer_physics_frame()` | 次の physics フレームの開始時 | physics delta |
| `Task.defer_physics()` | 次の physics フレームの終了時 | physics delta |

負のタイムアウトを指定した `Task.delay` はキャンセルされたタスクを返します。0 を指定すると
`0.0` で直ちに完了します。`ignore_pause` と `ignore_time_scale` は
基になる `SceneTreeTimer` に転送されます。

<a id="resource-loads-and-http"></a>

### リソースの読み込みと HTTP

`Task.load` はワーカースレッドを使用し、読み込まれたリソースで完了します。
`Task.http_*` は `HTTPRequest` を使用し、結果の辞書で完了します:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

どちらも失敗時にキャンセルされます。`404` などの HTTP エラーステータスコードでも
レスポンスボディ付きで完了します。タスクがキャンセルされるのは、リクエストの失敗と
タイムアウトのみです。

<a id="composition-semantics"></a>

## 合成のセマンティクス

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

**すべて** の入力が完了したときに完了します。結果は入力順の `Array` です。
いずれかの入力がキャンセルされるとキャンセルされます。空の入力は `[]` で完了します。

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

**すべて** の入力が、完了かキャンセルかにかかわらず確定したときに完了します。結果は
`Task` オブジェクトの `Array` です。空の入力は `[]` で完了します。

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

**最初に完了した** 入力の結果で完了します。すべての入力がキャンセルされると
キャンセルされます。空の入力は直ちにキャンセルされます。

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

キャンセルされた入力を含め、**いずれか** の入力が確定したときに完了します。結果は
生の値ではなく、確定した入力の `Task` です。空の入力は永久に保留中のままです。

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

`any` との違い: `any` は **完了した** 値を待機し、すべてがキャンセルされるまで
キャンセルされた入力を無視します。`race` は最初の **確定した** 入力を受け入れ、
それがキャンセルされていても受け入れます。

<a id="count-and-index"></a>

### count と index

`count` はすべての入力が確定した後、完了した入力の数で完了します。
`index` は最初に完了した入力の 0 始まりのインデックスで完了し、
すべての入力がキャンセルされるとキャンセルされます。

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### 空の入力の概要

| ファクトリ | 空の入力時の動作 |
| --- | --- |
| `all` | `[]` で完了 |
| `all_settled` | `[]` で完了 |
| `any` | キャンセル |
| `race` | 永久に保留中 |
| `count` | `0` で完了 |
| `index` | キャンセル |
| `Cancel.merged` | 直ちに要求済み |

<a id="init-normalization"></a>

## INIT の正規化

`Task.from(...)` は次の優先度で引数を正規化します。下の行ほど優先度が低くなります。

| INIT | ディスパッチ |
| --- | --- |
| `Object, String, Array` | メソッドが存在する場合は `from_bound_method_name`、そうでない場合はシグナルが存在すれば `from_filtered_signal_name` |
| `Object, String` | メソッドが存在する場合は `from_method_name`、そうでない場合はシグナルが存在すれば `from_signal_name` |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | タスクをラップします。すでにキャンセルされたタスクはキャンセル済みになります |
| `Object` | `wait()` を持つ場合は `from_method_name(object, &"wait")`、そうでなければ `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| プレーンな値 | `completed(value)` |

`Task.then(...)` は同じ考え方を使用しますが、対応する `then_*` メソッドに
ディスパッチします。

`Cancel.from(...)` には独自の正規化があります:

| INIT | ディスパッチ |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | それをラップします。すでに要求済みのキャンセルは要求済みになります |
| `Object` | `from_signal_name(object, &"completed")` |
| 空 | `canceled()` |
| それ以外 | 要求済みのキャンセル（およびエラーメッセージ） |

<a id="monitoring-and-deadlocks"></a>

## 監視とデッドロック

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

永久に待機する可能性があるカスタムタスクとキャンセルは、
`MonitoredCustomTask` / `MonitoredCustomCancel` から派生し、
`is_indefinitely_pending()` を実装する必要があります。

アドオンは保留中の監視対象オブジェクトを 1 フレームに 1 回確認します。デッドロックは、
`is_indefinitely_pending()` が `godot_task/monitor/confirm_frames` 回連続の確認で `true` を
返した後にのみ確定します（デフォルトは `2`）。確定した場合:

* 監視対象のタスクは `release_cancel()` を介してキャンセルされます。
* 監視対象のキャンセルは `request()` を介して要求されます。

検出後、モニターは同じフレーム内で最大
`godot_task/monitor/max_recursion` 回の追加パトロールを実行し、デッドロックしたタスクに
依存するタスクを確定できます。

監視は `godot_task/monitor/*` プロジェクト設定で制御されます。これはバグに対する
セーフティネットであり、通常の制御フローの仕組みではありません。

<a id="errors-and-debug-settings"></a>

## エラーとデバッグ設定

ファクトリメソッドは入力を検証します。エラー時には（`godot_task/debug/suppress_error_message` が
有効でない限り）アドオンのメッセージを出力し、例外をスローする代わりに
キャンセルされたタスク/キャンセルを返します。

厳密なメソッド検証とシグナル検証は、シグネチャを早期に拒否できます:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## 内部クラス

名前がアンダースコアで始まるクラスとファイル（たとえば
`_Autoload.gd`、`_Completed.gd`、`_From*.gd`）は実装の詳細です。
代わりに公開ファクトリと拡張ベースを使用してください。
