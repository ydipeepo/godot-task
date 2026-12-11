[문서 색인으로 돌아가기](index.md)

<a id="custom-tasks-and-cancels"></a>

# 사용자 정의 작업 및 취소

기본 제공 팩토리는 대부분의 경우를 처리합니다. 외부 이벤트나 리소스에 자체 타입이 필요할 때는 이 클래스들에서 파생하세요.

| 기본 클래스 | 사용하는 경우 |
| --- | --- |
| `CustomTask` | 사용자 정의 `Task` 구현이 필요할 때. |
| `CustomCancel` | 사용자 정의 취소 소스가 필요할 때. |
| `MonitoredCustomTask` | 사용자 정의 작업이 교착 상태에 빠질 수 있어 감지해야 할 때. |
| `MonitoredCustomCancel` | 사용자 정의 취소가 멈출 수 있어 감지해야 할 때. |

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

`CustomTask`는 `Task`의 내부 상태 관리를 구현합니다. 다음을 제공합니다:

* 생성자에 전달되는 디버그 이름
* `release_complete(result)` 또는 `release_cancel()`을 호출하는 이벤트
* `finalize()` 정리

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

### 규칙

* `release_complete` 또는 `release_cancel`을 **정확히 한 번** 호출하세요.
* `finalize()`는 작업이 종료된 후 정확히 한 번 호출됩니다. 직접 호출하지 마세요.
* `finalize()`에서 시그널 연결을 해제하고 리소스를 해제하세요.
* `CustomTask`는 대기 상태로 시작합니다. 릴리스할 때까지 완료되지 않습니다.
* 다른 `CustomTask`를 await하는 경우 `temporary_wait` / `temporary_release`를 사용하세요.
* 일반 `Task`를 await하는 경우 `get_cascade_cancel()`을 취소로 전달하세요.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

`super(name)`에 전달된 이름을 반환합니다. `Task.get_name`을 구현합니다.

**사용 사례:** 로그, 디버거 레이블, 테스트 어설션.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

`CustomTask`가 유지하는 상태를 반환합니다.

**사용 사례:** 정확한 상태가 필요한 진단 및 로깅.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

이 작업이 완료 또는 취소로 종료될 때 요청되는 공유 취소를 반환합니다.
작업이 이미 종료된 경우 반환되는 취소는 이미 요청된 상태입니다.

**사용 사례**

* 부모가 종료될 때 자식이 중지되도록 자식 `Task.wait(cancel)`에 전달합니다.
* 컴비네이터와 사용자 정의 작업에서 고아 대기를 방지합니다.
* 부모 결과만 여전히 필요할 때 백그라운드 작업을 중지합니다.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

반환된 취소를 수동으로 요청하지 마세요.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

`release_complete` 또는 `release_cancel`이 호출될 때까지 대기합니다. 취소 요청은 `release_cancel`을 통해 이 작업을 취소합니다.

**사용 사례:** 호출자가 기본 제공 작업과 똑같이 사용자 정의 작업을 await합니다.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

결과를 저장하고, 완료 상태로 전환하고, 대기자를 깨웁니다.

**사용 사례**

* 외부 작업이 성공하면 완료합니다.
* 수동 파이프라인의 최종 값을 게시합니다.
* 사용자 정의 이벤트 브리지에서 값을 반환합니다.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

취소됨 상태로 전환하고 대기자를 깨웁니다. `wait()`는 `null`을 반환합니다.

**사용 사례**

* 외부 작업을 실패 처리합니다.
* 필수 객체가 사라지면 중단합니다.
* 사용자 정의 타임아웃 또는 유효성 검사 실패를 구현합니다.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

호출자의 취소를 등록하지 않고 다른 `CustomTask`를 대기합니다. `object`로 `self`를 전달하세요.

**사용 사례**

* 내부 작업의 대기자를 방해하지 않고 사용자 정의 작업을 구성합니다.
* 여러 사용자 정의 작업에서 공유 작업을 대기합니다.
* `temporary_release`로 특정 대기자를 릴리스합니다.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

모든 호출은 일반적으로 `finalize()`에서 `temporary_release`와 짝을 이루어야 합니다.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

`temporary_wait(object)`로 생성된 대기를 릴리스합니다. `temporary_wait` 전에 발생한 릴리스는 기억되므로 대기가 즉시 반환됩니다.

**사용 사례**

* 내부 작업을 취소하지 않고 의존성을 취소합니다.
* `finalize()`에서 정리합니다.
* 종속 항목이 폐기되는 동안 작업이 종료되도록 합니다.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

작업이 종료될 때 정확히 한 번 호출되는 정리 훅입니다.

**사용 사례**

* 시그널 연결을 해제합니다.
* 워커 노드/타이머를 해제합니다.
* `temporary_wait` 참조를 릴리스합니다.

직접 호출하지 마세요.

<a id="complete-example-signal-backed-custom-task"></a>

### 전체 예제: 시그널 기반 사용자 정의 작업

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

### 전체 예제: 사용자 정의 작업 구성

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

`CustomCancel`은 `Cancel`의 내부 상태 관리를 구현합니다. 다음을 제공합니다:

* 생성자에 전달되는 디버그 이름
* `request()`를 호출하는 이벤트
* `finalize()` 정리

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### 규칙

* 이벤트가 발생하면 `request()`를 호출하세요. 이후 호출은 무시됩니다.
* `requested`는 한 번만 발생합니다.
* `finalize()`는 요청 후 정확히 한 번 호출됩니다. 직접 호출하지 마세요.
* `finalize()`에서 시그널 연결을 해제하고 리소스를 해제하세요.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

취소가 요청되었는지 여부를 반환합니다.

**사용 사례:** 취소 후 새 작업을 시작하지 않도록 방지하고, 테스트에서 상태를 어설션하고, 정리를 보호합니다.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

`super(name)`에 전달된 이름을 반환합니다.

**사용 사례:** 로그, 디버거 레이블, 테스트 어설션.

### CustomCancel.request

```gdscript
func request() -> void
```

취소를 요청하고, `requested`를 발생시키고, `finalize()`를 한 번 호출합니다.

**사용 사례**

* 버튼 또는 입력 액션이 취소를 요청합니다.
* 수명 객체가 해제됩니다.
* 사용자 정의 프로토콜이 중단 메시지를 수신합니다.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

요청 후 정확히 한 번 호출되는 정리 훅입니다.

**사용 사례**

* 소스 시그널의 연결을 해제합니다.
* 타이머 또는 워커를 해제합니다.
* 참조를 지웁니다.

직접 호출하지 마세요.

<a id="complete-example-custom-cancel-from-a-method"></a>

### 전체 예제: 메서드에서 사용자 정의 취소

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

`MonitoredCustomTask`는 애드온 모니터에 교착 상태를 보고하는 `CustomTask`입니다. 버그로 인해 작업이 영원히 대기 상태로 남을 수 있는 경우 사용하세요.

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

작업이 대기 중인 동안 주기적으로 호출됩니다. 향후 어떤 이벤트도 작업을 종료시킬 수 없을 때만 `true`를 반환하세요. 모니터는 `is_indefinitely_pending()`이 `godot_task/monitor/confirm_frames`번의 연속 검사에서 `true`를 반환한 후(기본값 `2`) `release_cancel()`을 호출합니다.

**사용 사례**

* 해제된 시그널 소유자를 감지합니다.
* 유실된 워커/연결을 감지합니다.
* 상태 머신에서 불가능한 상태를 감지합니다.

일반적인 타임아웃 로직으로 사용하지 마세요. 그 용도로는 `Cancel.timeout`을 사용하세요.

## MonitoredCustomCancel

`MonitoredCustomCancel`은 교착 상태를 보고하는 `CustomCancel`입니다. 취소 소스가 더 이상 발생할 수 없을 때 `is_indefinitely_pending()`에서 `true`를 반환하세요. 모니터는 구성된 연속 `true` 결과 횟수(`godot_task/monitor/confirm_frames`, 기본값 `2`) 이후 `request()`를 호출합니다.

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

## 사용자 정의 구현 체크리스트

1. `_init`에서 `super(name)`을 호출하세요.
2. 정확히 한 번 완료하거나 취소하세요.
3. `finalize()`를 구현하세요.
4. 연결한 시그널의 연결을 해제하세요.
5. 일반 `Task` 자식에는 `get_cascade_cancel()`을 사용하세요.
6. `CustomTask` 자식에는 `temporary_wait` / `temporary_release`를 사용하세요.
7. 영원히 대기할 가능성이 있으면 모니터링 변형에서 파생하고, 연속 검사에서 `is_indefinitely_pending()`이 `true`를 유지하도록 하세요.
8. 완료, 취소, 정리 경로에 대한 테스트를 추가하세요.
