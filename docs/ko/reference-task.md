[문서 색인으로 돌아가기](index.md)

<a id="task-reference"></a>

# Task 레퍼런스

`Task`는 협력적 취소 소스를 가진, 미래에 결정될 값을 나타내는 `Awaitable`입니다. 상태 모델은 [개념](concepts.md)을 참고하세요.

```gdscript
var result: Variant = await task.wait(cancel)
```

`wait()`가 반환된 후 태스크는 항상 완료되었거나 취소된 상태입니다. 완료된 태스크는 결과를 반환하고, 취소된 태스크는 `null`을 반환합니다.

<a id="constants"></a>

## 상수

| 상수 | 용도 |
| --- | --- |
| `Task.STATE_PENDING` | 대기 중, 대기자 없음. |
| `Task.STATE_PENDING_WITH_WAITERS` | 대기 중, 대기자 최소 하나. |
| `Task.STATE_COMPLETED` | 완료됨, 결과 사용 가능. |
| `Task.STATE_CANCELED` | 취소됨, 결과 없음. |
| `Task.SKIP` | 필터링된 시그널 인자에 대한 와일드카드. |

<a id="method-index"></a>

## 메서드 색인

| 메서드 | 반환값 | 일반적인 사용 사례 |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | 알려진 값을 감싸기. |
| [canceled](#taskcanceled) | `Task` | 실패 또는 즉시 취소를 나타내기. |
| [never](#tasknever) | `Task` | 취소가 올 때까지 분기를 대기 상태로 유지하기. |
| [with_operators](#taskwith_operators) | `Array` | 콜백/수동 완료 연결하기. |
| [from_method_name](#taskfrom_method_name) | `Task` | 이름으로 메서드 또는 코루틴 기다리기. |
| [from_method](#taskfrom_method) | `Task` | `Callable` 또는 람다 기다리기. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | 고정 인자로 이름이 지정된 메서드 기다리기. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | 동일하지만 인자를 배열로 받기. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | 고정 인자로 콜러블 기다리기. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | 동일하지만 인자를 배열로 받기. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | 이름이 지정된 시그널 기다리기. |
| [from_signal](#taskfrom_signal) | `Task` | `Signal` 값 기다리기. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | 일치하는 시그널 발생 기다리기. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | 동일하지만 필터를 배열로 받기. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | 일치하는 `Signal` 기다리기. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | 동일하지만 필터를 배열로 받기. |
| [from](#taskfrom) | `Task` | 동적 INIT 값 정규화하기. |
| [from_v](#taskfrom_v) | `Task` | 동일하지만 INIT을 배열로 받기. |
| [then_method_name](#taskthen_method_name) | `Task` | 이름이 지정된 메서드로 계속하기. |
| [then_method](#taskthen_method) | `Task` | 콜러블로 계속하기. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | 바인딩된 이름이 지정된 메서드로 계속하기. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | 동일하지만 인자를 배열로 받기. |
| [then_bound_method](#taskthen_bound_method) | `Task` | 바인딩된 콜러블로 계속하기. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | 동일하지만 인자를 배열로 받기. |
| [then](#taskthen) | `Task` | 동적 연속 처리 정규화하기. |
| [then_v](#taskthen_v) | `Task` | 동일하지만 연속 처리를 배열로 받기. |
| [all](#taskall) | `Task` | 모든 결과 기다리기. |
| [all_v](#taskall_v) | `Task` | 동일하지만 배열로 받기. |
| [all_settled](#taskall_settled) | `Task` | 모든 결과 확정 기다리기. |
| [all_settled_v](#taskall_settled_v) | `Task` | 동일하지만 배열로 받기. |
| [any](#taskany) | `Task` | 첫 번째 완료 결과 기다리기. |
| [any_v](#taskany_v) | `Task` | 동일하지만 배열로 받기. |
| [race](#taskrace) | `Task` | 첫 번째 확정 태스크 기다리기. |
| [race_v](#taskrace_v) | `Task` | 동일하지만 배열로 받기. |
| [count](#taskcount) | `Task` | 완료된 입력 개수 세기. |
| [count_v](#taskcount_v) | `Task` | 동일하지만 배열로 받기. |
| [index](#taskindex) | `Task` | 첫 번째 완료 입력의 인덱스. |
| [index_v](#taskindex_v) | `Task` | 동일하지만 배열로 받기. |
| [delay](#taskdelay) | `Task` | 지정한 초만큼 대기하기. |
| [defer](#taskdefer) | `Task` | 지연 큐의 끝에서 재개하기. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | 다음 유휴 프레임 시작 시 재개하기. |
| [defer_idle](#taskdefer_idle) | `Task` | 다음 유휴 프레임 끝에서 재개하기. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | 다음 물리 프레임 시작 시 재개하기. |
| [defer_physics](#taskdefer_physics) | `Task` | 다음 물리 프레임 끝에서 재개하기. |
| [unwrap](#taskunwrap) | `Task` | 중첩된 await 결과 평탄화하기. |
| [load](#taskload) | `Task` | 워커 스레드에서 리소스 로드하기. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | 한 번의 호출로 `all_v` 기다리기. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | 한 번의 호출로 `all_settled_v` 기다리기. |
| [wait_any_v](#taskwait_any_v) | `Variant` | 한 번의 호출로 `any_v` 기다리기. |
| [wait_race_v](#taskwait_race_v) | `Variant` | 한 번의 호출로 `race_v` 기다리기. |
| [wait_count_v](#taskwait_count_v) | `Variant` | 한 번의 호출로 `count_v` 기다리기. |
| [wait_index_v](#taskwait_index_v) | `Variant` | 한 번의 호출로 `index_v` 기다리기. |
| [wait_delay](#taskwait_delay) | `Variant` | 한 번의 호출로 `delay` 기다리기. |
| [wait_defer](#taskwait_defer) | `Variant` | 한 번의 호출로 `defer` 기다리기. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | 한 번의 호출로 `defer_idle_frame` 기다리기. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | 한 번의 호출로 `defer_idle` 기다리기. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | 한 번의 호출로 `defer_physics_frame` 기다리기. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | 한 번의 호출로 `defer_physics` 기다리기. |
| [wait](#taskwait) | `Variant` | 이 태스크 기다리기. |
| [is_pending](#taskis_pending) | `bool` | 대기 상태 검사하기. |
| [is_completed](#taskis_completed) | `bool` | 완료 상태 검사하기. |
| [is_canceled](#taskis_canceled) | `bool` | 취소 상태 검사하기. |
| [get_state](#taskget_state) | `int` | 정확한 상태 상수 읽기. |
| [get_name](#taskget_name) | `StringName` | 디버그 이름 읽기. |

<a id="creation"></a>

## 생성

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

이미 완료된 태스크를 생성합니다.

**사용 사례**

* 그렇지 않으면 `Task`를 반환하는 함수에서 동기 값을 반환합니다.
* `then` 체인을 시작합니다.
* 기본값 또는 대체 값을 제공합니다.
* 대기가 필요 없는 테스트를 작성합니다.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

이미 취소된 태스크를 생성합니다. `wait()`는 `null`을 반환합니다.

**사용 사례**

* 검증 실패 또는 사용할 수 없는 작업을 나타냅니다.
* 체인을 단락 처리합니다.
* 취소 경로를 테스트합니다.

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

스스로는 절대 완료되지 않는 태스크를 생성합니다.

**사용 사례**

* 다른 소스가 취소할 때까지 분기를 대기 상태로 유지합니다.
* 타임아웃 및 취소 동작을 테스트합니다.
* 조합에서 자리 표시자 슬롯을 유지합니다.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

`[task, complete: Callable, cancel: Callable]`을 반환합니다.

**사용 사례**

* 콜백을 통해 완료를 보고하는 API를 감쌉니다.
* 에디터 도구가 태스크를 수동으로 완료할 수 있게 합니다.
* 클래스 없이 사용자 정의 이벤트 브리지를 구축합니다.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

`complete` / `cancel` 중 정확히 하나만 한 번 호출하세요.

<a id="methods-and-callables"></a>

## 메서드와 콜러블

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

이름이 지정된 메서드를 호출하고 반환값을 결과로 사용합니다. 추가 `Callable` 인자가 하나 있는 메서드는 태스크의 취소 콜러블을 받습니다.

**사용 사례**

* `load_level()` 같은 기존 코루틴을 감쌉니다.
* `wait()` 메서드라는 일반적인 규칙(기본 이름)을 따릅니다.
* 오래 실행되는 메서드를 조합 가능한 값으로 변환합니다.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

`Callable`을 직접 호출합니다.

**사용 사례**

* 인라인 람다를 사용합니다.
* 변수에 저장된 콜러블을 감쌉니다.
* 콜러블이 이미 객체 참조를 갖고 있다면 객체 참조를 유지하지 않도록 합니다.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

인자를 앞에 붙여 이름이 지정된 메서드를 호출합니다.

**사용 사례**

* 매개변수화된 메서드를 재사용합니다.
* 부분 적용(`load("a")`, `load("b")`).
* 조합에서 호출 지점을 짧게 유지합니다.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

인자 배열을 위한 vararg가 아닌 변형입니다. 인자를 동적으로 구성할 때 사용합니다.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

인자를 앞에 붙여 콜러블을 호출합니다.

**사용 사례**

* 수신자와 인자를 람다에 바인딩합니다.
* 일반 콜러블을 인자 없는 작업으로 바꿉니다.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

인자 배열을 위한 vararg가 아닌 변형입니다.

<a id="signals"></a>

## 시그널

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

이름이 지정된 시그널의 다음 발생을 기다립니다. 결과는 시그널 인자의 `Array`입니다.

**사용 사례**

* 일회성 알림을 기다립니다.
* UI/애니메이션/오디오 완료 시그널을 기다립니다.
* `completed` 시그널 규칙(기본 이름)을 따릅니다.

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

`Signal` 값을 기다립니다.

**사용 사례**

* 호출자에게 이미 시그널 객체가 있습니다.
* 일반 API를 통해 시그널을 전달합니다.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

인자가 필터와 일치하는 시그널 발생을 기다립니다.

**사용 사례**

* 특정 엔티티 ID를 기다립니다.
* 특정 상태 전환을 기다립니다.
* 관련 없는 발생을 무시합니다.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

필터 배열을 위한 vararg가 아닌 변형입니다.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

`Signal` 값을 받는 필터링된 변형입니다.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

필터 배열을 위한 vararg가 아닌 변형입니다.

<a id="normalization"></a>

## 정규화

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

동적 INIT 값을 태스크로 정규화합니다. [INIT 표](concepts.md#init-normalization)를 참고하세요.

**사용 사례**

* 값, 콜러블, 시그널 또는 태스크를 받는 일반 API를 구축합니다.
* 구성을 태스크 소스로 역직렬화합니다.
* 플러그인이 제공하는 태스크 설명을 지원합니다.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

`from`의 vararg가 아닌 변형입니다.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## 연속 처리

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

이 태스크가 완료된 후 이름이 지정된 메서드를 실행합니다.

**사용 사례**

* 순차 파이프라인: load → parse → apply.
* await를 중첩하지 않고 결과를 후처리합니다.
* 각 단계를 이름이 지정된 메서드로 유지합니다.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

이 태스크가 취소되면 연속 처리는 호출되지 않고 반환된 태스크는 취소됩니다.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

이 태스크가 완료된 후 콜러블을 실행합니다.

**사용 사례**

* 인라인 변환.
* 결과를 다른 형태로 변환합니다.
* 이전 결과가 필요한 코루틴을 시작합니다.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

완료 후 인자를 앞에 붙여 이름이 지정된 메서드를 실행합니다.

**사용 사례**

* 매개변수화된 후처리 메서드를 재사용합니다.
* 다음 단계에 구성을 전달합니다.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

인자 배열을 위한 vararg가 아닌 변형입니다.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

완료 후 인자를 앞에 붙여 콜러블을 실행합니다.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

인자 배열을 위한 vararg가 아닌 변형입니다.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

동적 연속 처리를 정규화합니다. 값, 태스크, `wait()` 메서드가 있는 객체, 콜러블 또는 복합 설명을 받습니다.

**사용 사례**

* 데이터로 파이프라인을 구축합니다.
* 작업이 필요 없을 때 일반 값으로 계속합니다.
* 적절한 `then_*` 변형으로 디스패치합니다.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

`then`의 vararg가 아닌 변형입니다.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## 조합기

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

모든 입력이 완료될 때까지 기다립니다. 결과: 입력 순서대로 결과의 `Array`입니다. 입력 중 하나라도 취소되면 취소됩니다. 빈 입력은 `[]`로 완료됩니다.

**사용 사례**

* 독립적인 작업을 병렬로 실행합니다.
* 장면에 진입하기 전에 여러 리소스를 로드합니다.
* 여러 서비스의 결과를 수집합니다.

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

`all`의 vararg가 아닌 변형입니다.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

완료 또는 취소 여부와 관계없이 모든 입력이 확정될 때까지 기다립니다. 결과: `Task` 객체의 `Array`입니다. 입력 때문에 취소되는 일은 없습니다.

**사용 사례**

* 일부가 실패하더라도 모든 정리 또는 검증 단계를 실행합니다.
* 항목별 성공/실패를 보고합니다.
* 배치를 중단하지 않고 실패를 검사합니다.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

`all_settled`의 vararg가 아닌 변형입니다.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

첫 번째로 **완료된** 입력의 결과로 완료됩니다. 모든 입력이 취소되면 취소됩니다. 빈 입력은 취소됩니다.

**사용 사례**

* 가장 빠른 성공 응답을 선택합니다.
* 여러 미러 또는 캐시를 시도합니다.
* 여러 대안 시그널 중 하나를 기다립니다.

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

`any`의 vararg가 아닌 변형입니다.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

첫 번째 입력이 **확정**되면, 해당 입력이 취소되었더라도 완료됩니다. 결과는 확정된 입력을 나타내는 `Task`입니다. 빈 입력은 영원히 대기 상태로 남습니다.

**사용 사례**

* 실패를 포함해 어떤 작업이 먼저 끝났는지 감지합니다.
* 실패도 정보인 최초 완료 패턴을 구현합니다.
* 대기 중인 빈 race의 시간을 제한해야 할 때 `Cancel.timeout`과 결합합니다.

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

`race`의 vararg가 아닌 변형입니다.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

모든 입력이 확정될 때까지 기다리고 완료된 입력 수를 반환합니다.

**사용 사례**

* N개 작업 중 몇 개가 성공했는지 보고합니다.
* 부분 성공을 점수화합니다.
* 각 태스크를 유지하지 않고 배치 결과를 집계합니다.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

`count`의 vararg가 아닌 변형입니다.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

첫 번째로 완료된 입력의 0부터 시작하는 인덱스로 완료됩니다. 모든 입력이 취소되면 취소됩니다. 빈 입력은 취소됩니다.

**사용 사례**

* 어떤 대안이 성공했는지 확인합니다.
* 위치로 일치하는 리소스 또는 엔드포인트를 선택합니다.
* 어떤 시그널이 먼저 발생했는지 진단합니다.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

`index`의 vararg가 아닌 변형입니다.

<a id="timing"></a>

## 타이밍

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

`timeout`초 동안 기다립니다. 결과는 `timeout`입니다. 음수 타임아웃은 취소됩니다. 0은 즉시 `0.0`으로 완료됩니다.

**사용 사례**

* 페이싱: 쿨다운, 애니메이션 지연, 재시도 백오프.
* `Task.any`로 타임아웃 후 대체 수단을 제공합니다.
* `Cancel.timeout`으로 대기 중인 태스크 자체를 취소합니다.
* 파이프라인을 계속하기 전에 지연합니다.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

현재 지연 호출 큐의 끝에서 완료됩니다. 결과: `null`.

**사용 사례**

* 계속하기 전에 현재 시그널/콜백이 끝나게 합니다.
* 컨테이너가 수정되는 동안 재진입하지 않습니다.
* 긴 동기 루프를 여러 턴으로 나눕니다.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

다음 유휴 프레임 시작 시 완료됩니다. 결과: 프로세스 델타.

**사용 사례**

* 렌더링된 프레임 하나를 기다립니다.
* `_process` 기반 시각 효과와 동기화합니다.
* 테스트에서 타이밍 측정.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

다음 유휴 프레임 끝에서 완료됩니다. 결과: 프로세스 델타.

**사용 사례**

* 해당 프레임의 모든 유휴 처리가 실행될 때까지 기다립니다.
* 레이아웃/애니메이션 업데이트가 안정될 때까지 작업을 지연합니다.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

다음 물리 프레임 시작 시 완료됩니다. 결과: 물리 델타.

**사용 사례**

* 물리 처리와 동기화합니다.
* 물리 프레임 타이밍을 측정합니다.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

다음 물리 프레임 끝에서 완료됩니다. 결과: 물리 델타.

**사용 사례**

* 계속하기 전에 물리 해결을 기다립니다.
* 물리 콜백 이후까지 변경을 지연합니다.

<a id="results"></a>

## 결과

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

중첩된 `Awaitable` 결과를 풀어냅니다. `0`은 현재 태스크를 풀지 않고 감싸며, 음수 깊이는 취소됩니다.

**사용 사례**

* 메서드가 `Task`를 반환하고 호출자가 그 값을 원합니다.
* 중첩된 조합을 평탄화합니다.
* 이종 API를 정규화합니다.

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

워커 스레드에서 리소스를 로드합니다. 리소스로 완료되거나 오류 시 취소됩니다.

**사용 사례**

* 메인 스레드를 차단하지 않고 장면/리소스를 로드합니다.
* `all`로 여러 리소스를 병렬 로드합니다.
* 전환 전에 에셋을 미리 로드합니다.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

HTTP 팩토리는 동일한 결과 형식을 공유합니다:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

음수 타임아웃은 취소됩니다. `0`은 타임아웃 없음을 의미합니다. `404` 같은 오류 상태 코드도 응답과 함께 완료됩니다. 요청 실패와 타임아웃만 취소됩니다.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**사용 사례:** JSON/API 데이터 가져오기, 엔드포인트 폴링, 파일 다운로드.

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

**사용 사례:** 리소스 존재 여부 확인, 본문을 다운로드하지 않고 헤더 읽기.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**사용 사례:** 양식 제출, 리소스 생성, JSON 전송(`body`는 문자열).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**사용 사례:** 리소스 교체, 전체 문서 업로드.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**사용 사례:** 리소스 제거, 삭제 요청과 함께 본문 전송.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**사용 사례:** 허용된 메서드 확인(CORS 스타일 사전 요청), API 기능 검사.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**사용 사례:** 리소스 부분 업데이트, 최소 변경 문서 전송.

<a id="wait-helpers"></a>

## 대기 헬퍼

이들은 태스크를 생성하고 한 번의 호출로 기다립니다. 각각 마지막 인자로 선택적 `cancel: Cancel`을 받습니다. 나중에 태스크를 검사할 필요가 없을 때 사용하세요. `is_completed()` / `is_canceled()`가 필요하면 태스크를 명시적으로 생성하세요.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`all_v`를 기다립니다. 결과 배열을 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`all_settled_v`를 기다립니다. 태스크 배열을 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`any_v`를 기다립니다. 첫 번째 완료된 결과를 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`race_v`를 기다립니다. 첫 번째 확정된 태스크를 반환하거나, 외부 대기가 취소되면 `null`을 반환합니다.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`count_v`를 기다립니다. 완료된 개수를 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`index_v`를 기다립니다. 첫 번째 완료된 인덱스를 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

`delay`를 기다립니다. 지연 값을 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

`defer`를 기다립니다. 완료되었든 취소되었든 `null`을 반환합니다. 구분이 필요하면 `Task.defer()`를 직접 사용하세요.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

`defer_idle_frame`을 기다립니다. 프로세스 델타를 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

`defer_idle`을 기다립니다. 프로세스 델타를 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

`defer_physics_frame`을 기다립니다. 물리 델타를 반환하거나, 취소되면 `null`을 반환합니다.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

`defer_physics`를 기다립니다. 물리 델타를 반환하거나, 취소되면 `null`을 반환합니다.

<a id="inspection"></a>

## 검사

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

태스크가 확정될 때까지 기다립니다. 결과를 반환하거나, 취소되면 `null`을 반환합니다.

**사용 사례**

* 시그널/메서드 결과를 읽습니다.
* 조합에 참여합니다.
* 타임아웃 또는 외부 취소를 적용합니다.

`await`와 함께 사용해야 합니다. 태스크가 이미 확정되어 있으면 즉시 반환합니다.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

완료도 취소도 되지 않은 동안 `true`입니다.

**사용 사례**

* 중복 작업 시작 방지.
* 태스크에 아직 취소 소스가 필요한지 판단.
* 테스트에서 초기 상태 검증.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

결과를 사용할 수 있으면 `true`입니다.

**사용 사례**

* 완료된 `null` 결과와 취소를 구분.
* 재개된 후 태스크 확인.
* 배치 결과 검증.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

태스크가 취소되었으면 `true`입니다.

**사용 사례**

* 타임아웃/실패 보고.
* 정리 로직 분기.
* 테스트에서 취소 검증.

### Task.get_state

```gdscript
func get_state() -> int
```

`Task.STATE_*` 상수 중 하나를 반환합니다.

**사용 사례**

* 로깅 및 진단.
* 두 가지 대기 상태 구분.
* 상태를 직렬화하는 프로토콜 코드.

### Task.get_name

```gdscript
func get_name() -> StringName
```

`&"Task.delay"` 같은 디버그 이름을 반환합니다. 이름은 고유하지 않습니다.

**사용 사례**

* 로그 메시지.
* 디버거 레이블.
* 테스트 검증.
