[문서 색인으로 돌아가기](index.md)

<a id="recipes"></a>

# 레시피

일반적인 상황을 위한 구체적인 패턴입니다. 시그니처와 전체 동작은
[Task 레퍼런스](reference-task.md)와 [Cancel 레퍼런스](reference-cancel.md)를 참조하세요.

<a id="wrap-a-method-or-coroutine"></a>

## 메서드 또는 코루틴 감싸기

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

메서드에 인수가 없을 때는 `Task.from_method_name(self, &"load_level")`를 사용하세요.

<a id="wrap-a-one-shot-signal"></a>

## 일회성 시그널 감싸기

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

결과는 시그널 인수 배열입니다. 타임아웃과 완료된 시그널을 구분해야 한다면 작업 상태를 확인하세요.

<a id="wait-for-a-specific-signal-argument"></a>

## 특정 시그널 인수 대기

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## 메서드에 취소 제공

메서드는 추가 `Callable` 인수 하나를 받을 수 있습니다. 이를 호출하여 작업을 취소합니다.

```gdscript
var ready := false

func wait_until_ready(cancel: Callable) -> bool:
	while not ready:
		if cancel.is_valid():
			cancel.call()
			return false
		await get_tree().process_frame
	return true

var succeeded: Variant = await Task
	.from_method_name(self, &"wait_until_ready")
	.wait(Cancel.timeout(10.0))
```

<a id="run-independent-work-in-parallel"></a>

## 독립적인 작업을 병렬로 실행

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all`은 빠르게 실패합니다. 하나의 입력이 취소되면 집계 작업도 취소됩니다. 모든 항목을
시도해야 할 때는 `all_settled`를 사용하세요.

<a id="run-everything-and-inspect-each-outcome"></a>

## 모두 실행하고 각 결과 검사

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([
	Task.from_method_name(self, &"validate_a"),
	Task.from_method_name(self, &"validate_b"),
	Task.from_method_name(self, &"validate_c"),
])

for task: Task in tasks:
	if task.is_canceled():
		print("validation failed")
```

<a id="use-the-fastest-successful-result"></a>

## 가장 빠른 성공 결과 사용

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any`는 모든 입력이 취소될 때까지 취소된 입력을 무시합니다.

<a id="detect-the-first-settled-operation"></a>

## 가장 먼저 완료된 작업 감지

실패도 결과로 간주해야 할 때는 `race`를 사용하세요. 승자는 `Task`로 반환됩니다.

```gdscript
var winner: Variant = await Task.wait_race_v([
	Task.from_method_name(self, &"connect_primary"),
	Task.from_method_name(self, &"connect_backup"),
])

if winner.is_completed():
	print("connected")
else:
	print("the first attempt failed")
```

<a id="add-a-timeout-to-any-wait"></a>

## 모든 대기에 타임아웃 추가

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

작업 자체가 취소되었음을 알아야 할 때는 `Task.any(task, Task.delay(t))`보다
이 방법을 선호하세요.

<a id="cancel-a-whole-chain"></a>

## 전체 체인 취소

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"))

var task := Task
	.from_method_name(self, &"request_data")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")

var result: Variant = await task.wait(cancel)
```

취소가 요청되면 집계 작업이 취소되고, 연쇄가 대기 중인 자식 대기들을 중단합니다.

<a id="sequence-ui-steps"></a>

## UI 단계 순차 실행

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

슬로 모션이나 일시정지된 트리에서도 UI가 애니메이션되어야 할 때는
`ignore_time_scale = true`를 사용하세요:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## 작업을 프레임에 분산

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

작업이 현재 콜백만 벗어나면 되는 경우에는 `defer()`도 작동합니다.

<a id="flatten-a-task-returning-method"></a>

## Task를 반환하는 메서드 평탄화

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

`unwrap`이 없으면 결과는 내부 `Task`입니다.

<a id="build-a-task-from-configuration"></a>

## 구성으로 Task 생성

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from`은 일반 값, 콜러블, 시그널, 객체 및 복합 배열을 허용합니다.
[INIT 정규화](concepts.md#init-normalization)를 참조하세요.

<a id="bridge-a-callback-api"></a>

## 콜백 API 브리지

```gdscript
func request_from_server() -> Task:
	var opers := Task.with_operators()
	var task: Task = opers[0]
	var complete: Callable = opers[1]
	var cancel: Callable = opers[2]

	server.finished.connect(func(data): complete.call(data), CONNECT_ONE_SHOT)
	server.failed.connect(func(): cancel.call(), CONNECT_ONE_SHOT)
	server.request()

	return task
```

<a id="retry-with-backoff"></a>

## 백오프를 사용한 재시도

```gdscript
func retry(attempts: int, operation: Callable) -> Task:
	var task := Task.from_method(operation)
	for attempt: int in attempts - 1:
		task = task.then_method(func(value: Variant) -> Variant:
			return value).then_method(func(value: Variant) -> Variant:
				# This example only retries on cancellation.
				return value)
	return task
```

프로덕션 재시도는 일반적으로 명시적인 결과 검사가 필요합니다. 재시도 루프는
일반 코루틴에 두고, 각 시도에는 Task를 사용하세요:

```gdscript
func retry(attempts: int, operation: Callable, cancel: Cancel = null) -> Variant:
	for attempt: int in attempts:
		var task := Task.from_method(operation)
		var result: Variant = await task.wait(cancel)
		if task.is_completed():
			return result
		await Task.wait_delay(0.5 * (attempt + 1))
	return null
```

<a id="migrate-callback-nesting"></a>

## 콜백 중첩 마이그레이션

변경 전:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

변경 후:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## 사용자 정의 이벤트 클래스

콜백 브리지로 충분하지 않을 때는 `CustomTask` 또는 `CustomCancel`을 사용하세요. 전체 예제는
[사용자 정의 Task와 Cancel](reference-custom.md)을 참조하세요.

<a id="distinguish-completion-from-cancellation"></a>

## 완료와 취소 구분

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## 멈춘 사용자 정의 Task 방지

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

사용자 정의 Task의 경우 `MonitoredCustomTask`에서 파생하고
`is_indefinitely_pending()`을 구현하세요. [모니터링](concepts.md#monitoring-and-deadlocks)을 참조하세요.
