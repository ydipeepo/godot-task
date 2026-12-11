[Powrót do README](../../README.pl.md)

<a id="godot-task-documentation"></a>

# Dokumentacja Godot Task

Godot Task to dodatek GDScript, który zapewnia jedną abstrakcję awaitowalną dla sygnałów, korutyn, timerów, wczytywania zasobów i żądań HTTP. Jest przeznaczony do kodu pseudoasynchronicznego, w którym w przeciwnym razie trzeba by zagnieżdżać wywołania zwrotne.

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

## Mapa dokumentacji

| Dokument | Przeczytaj, gdy musisz... |
| --- | --- |
| [Pojęcia](concepts.md) | Zrozumieć stany, anulowanie, wartości INIT i monitorowanie |
| [Dokumentacja Task](reference-task.md) | Sprawdzić metodę `Task`, jej wynik i przypadki użycia |
| [Dokumentacja Cancel](reference-cancel.md) | Sprawdzić źródło `Cancel` lub idiom anulowania |
| [Własne zadania i anulowania](reference-custom.md) | Zaimplementować własne `Task` lub `Cancel` |
| [Receptury](recipes.md) | Skopiować wzorzec dla konkretnej sytuacji |

<a id="requirements-and-installation"></a>

## Wymagania i instalacja

* Godot **4.8** lub nowszy.
* Skopiuj `addons/godot-task` do swojego projektu.
* Włącz **Godot Task** w **Project > Project Settings > Plugins**.
* Wtyczka automatycznie dodaje singleton `_TaskAutoload`.

<a id="what-the-add-on-gives-you"></a>

## Co oferuje dodatek

* `Task`: wartość rozstrzygana w przyszłości, która może znajdować się w stanach **oczekiwania**, **ukończenia** i **anulowania**.
* `Cancel`: jednokierunkowe żądanie anulowania, które można składać, ograniczać czasowo i filtrować według argumentów sygnału.
* `CustomTask` / `CustomCancel`: punkty rozszerzeń dla zdarzeń zewnętrznych.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: klasy bazowe zadań i anulowań dla własnych implementacji, które zgłaszają zakleszczenia.
* Kombinatory: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Standardowe źródła: metody, metody powiązane, sygnały, filtrowane sygnały, opóźnienia, granice klatek, wczytywanie zasobów i żądania HTTP.

<a id="five-minute-tour"></a>

## Pięciominutowy przegląd

<a id="await-a-value"></a>

### Oczekiwanie na wartość

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Oczekiwanie na sygnał

Wynikiem jest `Array` zawierająca argumenty sygnału.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Oczekiwanie na metodę lub korutynę

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Anulowanie oczekiwania

Przekazanie `Cancel` anuluje oczekiwanie **oraz** samo zadanie.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Składanie zadań

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Ustawienia projektu

Wtyczka definiuje następujące ustawienia w **Project > Project Settings**:

| Ustawienie | Domyślna | Cel |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Włącz monitorowanie zakleszczeń. |
| `godot_task/monitor/max_recursion` | `3` | Maksymalna liczba kolejnych patroli po wykryciu zakleszczenia. `0` wyłącza kolejne patrole. |
| `godot_task/monitor/confirm_frames` | `2` | Liczba kolejnych wyników `true` wymaganych, zanim zadanie/anulowanie zostanie rozstrzygnięte. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Anuluj pozostałe monitorowane obiekty przy wyjściu. |
| `godot_task/debug/suppress_error_message` | `false` | Wyłącz komunikaty błędów dodatku. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Waliduj sygnatury metod podczas tworzenia zadania. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Waliduj filtry sygnałów podczas tworzenia anulowania/zadania. |

<a id="license"></a>

## Licencja

MIT. Zobacz [LICENSE](../../LICENSE).
