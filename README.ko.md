# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task는 의사 비동기 프로그래밍을 위한 GDScript 애드온입니다. 신호, 코루틴, 타이머, 리소스 로드, HTTP 요청을 await할 수 있는 `Task` 값으로 변환하며, `Cancel`을 통한 협력적 취소를 지원합니다.

```gdscript
# 신호를 기다리고 그 인자를 읽습니다.
var args: Variant = await Task.from_signal_name(self, &"completed").wait()

# 작업을 병렬로 실행하고 결과를 입력 순서대로 수집합니다.
var results: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_method_name(self, &"load_data"),
	Task.http_get("https://example.com/data.json"),
])
```

**Godot 4.8** 이상이 필요합니다.

## 설치

1. `addons/godot-task`를 프로젝트의 `addons/` 디렉터리에 복사합니다.
2. **Project > Project Settings > Plugins**에서 **Godot Task**를 활성화합니다.
3. 플러그인이 `_TaskAutoload` 싱글턴을 자동으로 등록합니다.

## 문서

| 문서 | 내용 |
| --- | --- |
| [문서 색인](docs/ko/index.md) | 개요 및 문서 안내 |
| [개념](docs/ko/concepts.md) | Task 상태, 취소, INIT 정규화, 모니터링 |
| [Task 레퍼런스](docs/ko/reference-task.md) | 모든 `Task` 메서드, 시그니처, 동작 및 사용 사례 |
| [Cancel 레퍼런스](docs/ko/reference-cancel.md) | 모든 `Cancel` 메서드 및 사용 사례 |
| [사용자 정의 Task와 Cancel](docs/ko/reference-custom.md) | `CustomTask`, `CustomCancel`, 모니터링 변형 |
| [레시피](docs/ko/recipes.md) | 일반적인 상황을 위한 복사-붙여넣기 패턴 |

## 한눈에 보기

```gdscript
# 완료됨 / 취소됨 / 영원히 대기 중.
var a := Task.completed(123)
var b := Task.canceled()
var c := Task.never()

# 메서드, 신호, 동적 값을 감쌉니다.
var d := Task.from_method_name(self, &"do_work")
var e := Task.from_signal_name(self, &"finished")
var f := Task.from(self, &"do_work", [1, 2])

# 조합합니다.
var all := Task.all(a, d, 7)
var first := Task.any(d, e)
var settled := Task.all_settled(a, b)

# 대기를 취소합니다.
var result: Variant = await Task.delay(10.0).wait(Cancel.timeout(1.0))
```

## 라이선스

이 프로젝트의 모든 내용은 첨부된 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) 라이선스에 따라 라이선스됩니다.

### 저작자 표시

저작자 표시는 필수는 아니지만 감사히 여깁니다. 크레딧을 남기고 싶으시다면 "Ydi"로 표시해 주세요.
