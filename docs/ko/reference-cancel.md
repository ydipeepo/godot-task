[문서 색인으로 돌아가기](index.md)

<a id="cancel-reference"></a>

# Cancel 레퍼런스

`Cancel`은 단방향 취소 요청입니다. 대기 상태로 시작하고, 한 번 요청됨 상태가 되며, 다시 대기 상태로 돌아가지 않습니다.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

취소 시맨틱은 [Concepts](concepts.md#cancellation)를 참조하세요.

<a id="members"></a>

## 멤버

### Cancel.SKIP

필터링된 시그널 인수에 대한 와일드카드 값입니다.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

취소가 요청될 때 정확히 한 번 방출됩니다. 요청이 이미 발생했을 수 있는 경우에는 `is_requested()`를 사용하는 것이 좋습니다.

**사용 사례**

* 취소 소스가 발동하면 즉시 정리를 실행합니다.
* UI 업데이트(버튼 활성화/비활성화).
* `Cancel`을 다른 시스템으로 브리지합니다.

<a id="method-index"></a>

## 메서드 색인

| 메서드 | 반환 | 일반적인 사용 사례 |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | 이미 요청된 소스. |
| [with_operators](#cancelwith_operators) | `Array` | 수동/외부 취소. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | 이름이 지정된 시그널이 발동할 때 취소. |
| [from_signal](#cancelfrom_signal) | `Cancel` | `Signal`이 발동할 때 취소. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | 일치하는 방출 시 취소. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | 동일하지만 필터가 배열에 있음. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | `Signal`에 대한 필터링된 변형. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | 동일하지만 필터가 배열에 있음. |
| [from](#cancelfrom) | `Cancel` | 동적 INIT 값을 정규화. |
| [from_v](#cancelfrom_v) | `Cancel` | 동일하지만 INIT 배열 사용. |
| [timeout](#canceltimeout) | `Cancel` | 기한. |
| [deferred](#canceldeferred) | `Cancel` | 현재 프레임이 끝날 때 취소. |
| [merged](#cancelmerged) | `Cancel` | 취소 소스 결합. |
| [merged_v](#cancelmerged_v) | `Cancel` | 동일하지만 배열 사용. |
| [is_requested](#cancelis_requested) | `bool` | 취소 상태 읽기. |
| [get_name](#cancelget_name) | `StringName` | 디버그 이름. |

<a id="creation"></a>

## 생성

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

이미 요청된 cancel을 생성합니다.

**사용 사례**

* 즉시 중단을 나타냅니다.
* Cancel을 반환하는 메서드를 조기 종료합니다.
* 취소 경로를 테스트합니다.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

`[cancel, request: Callable]`을 반환합니다.

**사용 사례**

* 시그널이 아닌 이벤트(메서드 호출, UI 동작)를 브리지합니다.
* 에디터 도구가 수동으로 취소를 요청할 수 있게 합니다.
* 클래스 없이 사용자 지정 취소를 구성합니다.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

`request`를 한 번 호출합니다. 이후 호출은 무시됩니다.

<a id="signal-sources"></a>

## 시그널 소스

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

지정된 이름의 시그널이 발동하면 취소를 요청합니다.

**사용 사례**

* 노드가 트리에서 나가거나 대화 상자가 닫힐 때 작업을 취소합니다.
* 기존 `completed` 시그널(기본 이름)을 사용합니다.
* 장시간 실행되는 대기를 수명 시그널에 연결합니다.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

`Signal`이 발동하면 취소를 요청합니다.

**사용 사례**

* 호출자에게 이미 시그널 객체가 있습니다.
* 제네릭 API를 통해 시그널을 전달합니다.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

일치하는 시그널 방출 시 취소를 요청합니다.

**사용 사례**

* 특정 항목이 제거될 때만 취소합니다.
* 관련 없는 상태 변경은 무시합니다.
* id로 필터링하고 나머지는 `Cancel.SKIP`을 사용합니다.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

필터 배열을 위한 비-vararg 변형입니다.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

`Signal` 값을 받는 필터링된 변형입니다.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

필터 배열을 위한 비-vararg 변형입니다.

<a id="normalization"></a>

## 정규화

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

동적 INIT 값을 cancel로 정규화합니다. [Cancel INIT 표](concepts.md#init-normalization)를 참조하세요.

**사용 사례**

* 제네릭 취소 API를 구성합니다.
* 시그널, 객체, cancel 또는 작업 설명을 받습니다.
* 플러그인이 제공하는 취소 소스를 지원합니다.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

비-vararg 변형입니다. `from`이 받았을 인수 배열을 전달하세요:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## 타이밍 및 구성

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

`timeout_`초 후에 취소를 요청합니다. 값이 `0` 이하이면 즉시 요청합니다.

**사용 사례**

* 네트워크 요청이나 긴 대기에 제한을 둡니다.
* 재시도 기한을 구현합니다.
* 멈춘 사용자 지정 작업에 대비합니다.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

현재 프레임이 끝날 때 취소를 요청합니다.

**사용 사례**

* 현재 콜백이 끝난 후 취소합니다.
* 컨테이너가 수정되는 동안 취소하는 것을 피합니다.
* "한 턴 후 취소" 동작을 테스트합니다.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

어느 입력이든 요청하면 취소를 요청합니다. 빈 `merged()`는 이미 요청된 상태입니다.

**사용 사례**

* 타임아웃, UI 취소 버튼, 수명 시그널을 결합합니다.
* 여러 시스템이 동일한 작업을 중지할 수 있게 합니다.
* 화면에 대한 취소 소스를 중앙화합니다.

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

INIT 값 배열을 위한 비-vararg 변형입니다.

<a id="inspection"></a>

## 검사

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

취소가 요청되면 `true`입니다. 다시 `false`로 돌아가지 않습니다.

**사용 사례**

* 정리가 이미 실행되었는지 확인합니다.
* 취소 후 추가 작업을 예약하지 않습니다.
* 테스트에서 상태를 검증합니다.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

`&"Cancel.timeout"` 같은 디버그 이름을 반환합니다. 이름은 고유하지 않습니다.

**사용 사례**

* 로깅.
* 디버거 레이블.
* 테스트 검증.
