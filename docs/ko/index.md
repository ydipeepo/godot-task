[README로 돌아가기](../../README.ko.md)

<a id="godot-task-documentation"></a>

# Godot Task 문서

Godot Task는 시그널, 코루틴, 타이머, 리소스 로드 및 HTTP 요청에 대해 단일 await 가능한 추상화를 제공하는 GDScript 애드온입니다. 콜백이 중첩되어야 하는 의사 비동기 코드를 위해 설계되었습니다.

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

## 문서 맵

| 문서 | 다음이 필요할 때 읽으세요... |
| --- | --- |
| [개념](concepts.md) | 상태, 취소, INIT 값 및 모니터링 이해 |
| [Task 레퍼런스](reference-task.md) | `Task` 메서드, 결과 및 사용 사례 조회 |
| [Cancel 레퍼런스](reference-cancel.md) | `Cancel` 소스 또는 취소 관용구 조회 |
| [사용자 정의 태스크 및 취소](reference-custom.md) | 자체 `Task` 또는 `Cancel` 구현 |
| [레시피](recipes.md) | 구체적인 상황에 맞는 패턴 복사 |

<a id="requirements-and-installation"></a>

## 요구 사항 및 설치

* Godot **4.8** 이상.
* `addons/godot-task`를 프로젝트에 복사합니다.
* **프로젝트 > 프로젝트 설정 > 플러그인**에서 **Godot Task**를 활성화합니다.
* 플러그인은 `_TaskAutoload` 싱글턴을 자동으로 추가합니다.

<a id="what-the-add-on-gives-you"></a>

## 애드온이 제공하는 것

* `Task`: **pending**, **completed**, **canceled** 상태를 가지는 미래에 결정되는 값입니다.
* `Cancel`: 조합하고, 시간 제한을 두고, 시그널 인자로 필터링할 수 있는 단방향 취소 요청입니다.
* `CustomTask` / `CustomCancel`: 외부 이벤트를 위한 확장 지점입니다.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: 교착 상태를 보고하는 사용자 정의 구현용 작업 및 취소 기반 클래스입니다.
* 조합기: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* 표준 소스: 메서드, 바인딩된 메서드, 시그널, 필터링된 시그널, 지연, 프레임 경계, 리소스 로드 및 HTTP 요청.

<a id="five-minute-tour"></a>

## 5분 둘러보기

<a id="await-a-value"></a>

### 값 대기

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### 시그널 대기

결과는 시그널 인자를 담은 `Array`입니다.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### 메서드 또는 코루틴 대기

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### 대기 취소

`Cancel`을 전달하면 대기 **및** 태스크 자체가 취소됩니다.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### 태스크 조합

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## 프로젝트 설정

플러그인은 **프로젝트 > 프로젝트 설정** 아래에 다음 설정을 정의합니다:

| 설정 | 기본값 | 목적 |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | 교착 상태 모니터링을 활성화합니다. |
| `godot_task/monitor/max_recursion` | `3` | 교착 상태가 감지된 후 최대 후속 점검 횟수입니다. `0`은 후속 점검을 비활성화합니다. |
| `godot_task/monitor/confirm_frames` | `2` | 태스크/취소가 확정되기 전에 필요한 연속 `true` 결과 수입니다. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | 종료 시 남은 모니터링 대상 객체를 취소합니다. |
| `godot_task/debug/suppress_error_message` | `false` | 애드온 오류 메시지를 억제합니다. |
| `godot_task/debug/enable_strict_method_validation` | `false` | 태스크 생성 시 메서드 시그니처를 검증합니다. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | 취소/태스크 생성 시 시그널 필터를 검증합니다. |

<a id="license"></a>

## 라이선스

MIT. [LICENSE](../../LICENSE)를 참조하세요.
