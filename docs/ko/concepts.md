[문서 색인으로 돌아가기](index.md)

<a id="concepts"></a>

# 개념

이 페이지는 API 뒤에 있는 모델을 설명합니다. 메서드별 세부 사항은
[Task 참조](reference-task.md) 및 [Cancel 참조](reference-cancel.md)를 참조하세요.

## Awaitable

`Awaitable`은 최소 인터페이스입니다:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()`는 `await`와 함께 호출해야 합니다. 반환값은 다음과 같습니다:

* 작업이 **완료**되었을 때 결과
* 작업이 **취소**되었을 때 `null`

`Task`가 주요 구현입니다. `Awaitable`을 직접 구현하지 말고,
대신 [CustomTask](reference-custom.md)에서 파생하세요.

<a id="task-lifecycle"></a>

## Task 수명 주기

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

`Task`는 항상 정확히 하나의 상태에 있습니다:

| 상수 | 값 | 의미 | 종료 |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | 아직 결과가 없으며, 대기 중인 호출자가 없습니다. | 아니요 |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | 아직 결과가 없으며, 하나 이상의 호출자가 `wait()` 중입니다. | 아니요 |
| `Task.STATE_COMPLETED` | 2 | 결과를 사용할 수 있습니다. | 예 |
| `Task.STATE_CANCELED` | 3 | 결과가 없습니다. | 예 |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

완료되거나 취소된 후에는 작업이 다시 변경되지 않습니다.
`await task.wait(...)` 후 작업은 항상 완료되었거나 취소된 상태입니다.

<a id="reading-the-result"></a>

### 결과 읽기

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

완료된 작업은 `null`을 반환하는 것이 정상일 수 있습니다. `null`이 유효한 결과인 경우,
await 후에는 항상 `is_completed()` / `is_canceled()`를 확인하세요. `all_settled()`에도
같은 원칙이 적용되며, 이 메서드는 원시 값 대신 `Task` 객체의 배열을 반환합니다.

<a id="inspection"></a>

### 상태 확인

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

두 pending 상수와 수동으로 비교하는 대신 `is_pending()`을 사용하세요.

<a id="cancellation"></a>

## 취소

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

`Cancel`은 단방향 요청입니다:

```text
pending -> requested (terminal)
```

이는 협력적으로 동작합니다. 작업은 `wait()`에 전달된 cancel을 관찰합니다:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

작업이 pending인 동안 cancel이 취소를 요청하면:

1. `wait()`가 `null`을 반환합니다.
2. 작업 상태가 `STATE_CANCELED`가 됩니다.
3. 작업이 소유한 모든 리소스가 정리됩니다.

작업이 이미 완료된 경우, 이미 요청된 cancel을 전달해도 결과를 버리지 않으며,
`wait()`는 저장된 결과를 즉시 반환합니다.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### 취소는 대기만이 아니라 작업의 일부입니다

대기를 취소하면 작업도 취소됩니다. 이는 의도된 동작입니다. 취소된 `Task`는 다른 작업이
관찰할 수 있는 확정된 값입니다. 또한 대기가 취소된 후에는 작업을 재사용해서는 안 된다는
뜻입니다.

<a id="combining-cancellation-sources"></a>

### 취소 소스 결합

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

빈 `Cancel.merged()`는 이미 요청된 상태입니다. `Cancel.merged(a, b)`는
입력 중 하나라도 요청되는 즉시 요청됩니다.

<a id="propagating-cancellation-through-a-chain"></a>

### 체인을 통한 취소 전파

작업이 다른 작업을 await하고, 부모가 확정될 때 자식 작업을 중지해야 하는 경우
`CustomTask.get_cascade_cancel()`을 사용하세요:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

반환된 cancel은 부모가 완료되거나 **또는** 취소될 때 요청됩니다. 이는 합성의
한 분기만 필요한 경우 자식 대기가 고아로 남는 것을 방지합니다.

다른 `CustomTask`를 기다리는 사용자 정의 작업의 경우 `wait()` 대신
`temporary_wait(self)` / `temporary_release(self)`를 사용하세요.
[사용자 정의 작업과 취소](reference-custom.md)를 참조하세요.

<a id="task-sources"></a>

## Task 소스

<a id="completed-canceled-and-never"></a>

### 완료됨, 취소됨, never

| 팩터리 | 상태 | 결과 |
| --- | --- | --- |
| `Task.completed(value)` | 완료됨 | `value` |
| `Task.canceled()` | 취소됨 | `null` |
| `Task.never()` | Pending | `Cancel` 없이는 절대 완료되지 않음 |
| `Task.with_operators()` | Pending | 반환된 callable에 의해 확정됨 |

`Task.with_operators()`는 `[task, complete, cancel]`을 반환합니다. `complete` 또는
`cancel` 중 정확히 하나를 한 번만 호출하세요.

<a id="methods-and-coroutines"></a>

### 메서드와 코루틴

`Task.from_method` / `from_method_name`은 메서드를 호출하고 반환값을 결과로 사용합니다.
메서드는 코루틴일 수 있습니다(내부에서 `await` 사용).

메서드가 마지막 인수로 추가 `Callable` 하나를 받으면, 작업은 해당 메서드에
자신의 취소 callable을 전달합니다:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

바인딩된 변형은 제공된 인수를 앞에 추가합니다:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### 시그널

시그널 기반 작업은 다음 번 시그널 발생 시 완료됩니다. 그 결과는 시그널 인수의
`Array`입니다:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

필터링된 변형은 일치하는 시그널 발생을 기다립니다:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* 필터 크기는 시그널 인수 개수와 일치해야 합니다.
* `Task.SKIP` / `Cancel.SKIP`는 해당 인수의 모든 값과 일치합니다.
* 필터가 없으면 첫 번째 시그널 발생이 우선합니다.

<a id="delay-and-frame-boundaries"></a>

### 지연과 프레임 경계

| 팩터리 | 완료 시점 | 결과 |
| --- | --- | --- |
| `Task.delay(t)` | `t`초 후 | `t` |
| `Task.defer()` | 현재 지연 큐의 끝 | `null` |
| `Task.defer_idle_frame()` | 다음 idle 프레임 시작 | 프로세스 델타 |
| `Task.defer_idle()` | 다음 idle 프레임 끝 | 프로세스 델타 |
| `Task.defer_physics_frame()` | 다음 physics 프레임 시작 | 물리 델타 |
| `Task.defer_physics()` | 다음 physics 프레임 끝 | 물리 델타 |

음수 타임아웃의 `Task.delay`는 취소된 작업을 반환하고, 0은 `0.0`으로 즉시
완료됩니다. `ignore_pause`와 `ignore_time_scale`은 기본 `SceneTreeTimer`로
전달됩니다.

<a id="resource-loads-and-http"></a>

### 리소스 로드와 HTTP

`Task.load`는 워커 스레드를 사용하며 로드된 리소스로 완료됩니다.
`Task.http_*`는 `HTTPRequest`를 사용하며 결과 딕셔너리로 완료됩니다:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

둘 다 실패하면 취소됩니다. `404`와 같은 HTTP 오류 상태 코드도 응답 본문과
함께 완료됩니다. 요청 실패와 타임아웃만 작업을 취소합니다.

<a id="composition-semantics"></a>

## 합성 의미론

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

**모든** 입력이 완료되면 완료됩니다. 결과는 입력 순서를 따르는 `Array`입니다.
입력 중 하나라도 취소되면 취소됩니다. 빈 입력은 `[]`로 완료됩니다.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

**모든** 입력이 완료되었든 취소되었든 확정되면 완료됩니다. 결과는 `Task` 객체의
`Array`입니다. 빈 입력은 `[]`로 완료됩니다.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

**가장 먼저 완료된** 입력의 결과로 완료됩니다. 모든 입력이 취소되면 취소됩니다.
빈 입력은 즉시 취소됩니다.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

취소된 입력을 포함하여 **어느** 입력이든 확정되면 완료됩니다. 결과는 원시 값이 아니라
확정된 입력을 나타내는 `Task`입니다. 빈 입력은 영원히 pending 상태로 남습니다.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

`any`와의 차이: `any`는 **완료된** 값을 기다리고 모든 입력이 취소될 때까지 취소된
입력을 무시합니다. `race`는 첫 번째로 **확정된** 입력을 받아들이며, 그 입력이
취소된 입력이어도 됩니다.

<a id="count-and-index"></a>

### count와 index

`count`는 모든 입력이 확정된 후 완료된 입력 수로 완료됩니다.
`index`는 첫 번째로 완료된 입력의 0부터 시작하는 인덱스로 완료되며, 모든 입력이
취소되면 취소됩니다.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### 빈 입력 요약

| 팩터리 | 빈 입력 동작 |
| --- | --- |
| `all` | `[]`로 완료됨 |
| `all_settled` | `[]`로 완료됨 |
| `any` | 취소됨 |
| `race` | 영원히 pending |
| `count` | `0`으로 완료됨 |
| `index` | 취소됨 |
| `Cancel.merged` | 즉시 요청됨 |

<a id="init-normalization"></a>

## INIT 정규화

`Task.from(...)`는 다음 우선순위에 따라 인수를 정규화합니다. 아래쪽 행일수록 우선순위가
낮습니다.

| INIT | 디스패치 |
| --- | --- |
| `Object, String, Array` | 메서드가 존재하면 `from_bound_method_name`, 그렇지 않고 시그널이 존재하면 `from_filtered_signal_name` |
| `Object, String` | 메서드가 존재하면 `from_method_name`, 그렇지 않고 시그널이 존재하면 `from_signal_name` |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | 작업을 감쌉니다. 이미 취소된 작업은 취소된 상태가 됩니다 |
| `Object` | `wait()`가 있으면 `from_method_name(object, &"wait")`, 그렇지 않으면 `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| 일반 값 | `completed(value)` |

`Task.then(...)`도 같은 개념을 사용하지만 해당 `then_*` 메서드로 디스패치합니다.

`Cancel.from(...)`에는 자체 정규화가 있습니다:

| INIT | 디스패치 |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | 이를 감쌉니다. 이미 요청된 cancel은 요청된 상태가 됩니다 |
| `Object` | `from_signal_name(object, &"completed")` |
| 비어 있음 | `canceled()` |
| 그 외 | 요청된 cancel(및 오류 메시지) |

<a id="monitoring-and-deadlocks"></a>

## 모니터링 및 교착 상태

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

영원히 대기할 수 있는 사용자 정의 작업과 cancel은 `MonitoredCustomTask` /
`MonitoredCustomCancel`에서 파생하고 `is_indefinitely_pending()`을 구현해야 합니다.

애드온은 프레임마다 한 번씩 pending 상태의 모니터링 대상 객체를 검사합니다. 교착 상태는
`is_indefinitely_pending()`이 `godot_task/monitor/confirm_frames`번 연속 검사에서
`true`를 반환한 후에만 확인됩니다(기본값 `2`). 확인되면:

* 모니터링 대상 작업은 `release_cancel()`을 통해 취소됩니다.
* 모니터링 대상 cancel은 `request()`를 통해 요청됩니다.

감지 후 모니터는 같은 프레임에서 최대 `godot_task/monitor/max_recursion`번의
후속 점검을 실행하여 교착 상태에 빠진 작업에 의존하는 작업을 확정할 수 있습니다.

모니터링은 `godot_task/monitor/*` 프로젝트 설정으로 제어됩니다. 이는 버그를 위한
안전망이며, 일반적인 제어 흐름 메커니즘이 아닙니다.

<a id="errors-and-debug-settings"></a>

## 오류 및 디버그 설정

팩터리 메서드는 입력을 검증합니다. 오류가 발생하면
(`godot_task/debug/suppress_error_message`가 활성화되어 있지 않은 경우) 애드온 메시지를
출력하고 예외를 던지는 대신 취소된 작업/cancel을 반환합니다.

엄격한 메서드 및 시그널 검증은 시그니처를 조기에 거부할 수 있습니다:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## 내부 클래스

이름이 밑줄로 시작하는 클래스와 파일(예: `_Autoload.gd`, `_Completed.gd`, `_From*.gd`)은
구현 세부 사항입니다. 대신 공개 팩터리와 확장 기반 클래스를 사용하세요.
