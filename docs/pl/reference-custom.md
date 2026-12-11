[Powrót do indeksu dokumentacji](index.md)

<a id="custom-tasks-and-cancels"></a>

# Niestandardowe zadania i anulowania

Wbudowane fabryki pokrywają większość przypadków. Gdy zdarzenie zewnętrzne lub zasób wymaga własnego typu, dziedzicz z tych klas.

| Bazowa | Użyj, gdy |
| --- | --- |
| `CustomTask` | Potrzebujesz niestandardowej implementacji `Task`. |
| `CustomCancel` | Potrzebujesz niestandardowego źródła anulowania. |
| `MonitoredCustomTask` | Niestandardowe zadanie może doprowadzić do zakleszczenia i powinno być wykrywane. |
| `MonitoredCustomCancel` | Niestandardowe anulowanie może utknąć i powinno być wykrywane. |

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

`CustomTask` implementuje księgowanie `Task`. Zapewniasz:

* nazwę debugowania przekazywaną do konstruktora;
* zdarzenie, które wywołuje `release_complete(result)` lub `release_cancel()`;
* czyszczenie w `finalize()`.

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

### Zasady

* Wywołaj `release_complete` lub `release_cancel` **dokładnie raz**.
* `finalize()` jest wywoływane dokładnie raz po zakończeniu zadania. Nie wywołuj go samodzielnie.
* Odłącz sygnały i zwolnij zasoby w `finalize()`.
* `CustomTask` rozpoczyna się w stanie oczekiwania. Nie kończy się, dopóki go nie zwolnisz.
* Jeśli oczekujesz na inne `CustomTask`, użyj `temporary_wait` / `temporary_release`.
* Jeśli oczekujesz na zwykłe `Task`, przekaż `get_cascade_cancel()` jako anulowanie.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Zwraca nazwę przekazaną do `super(name)`. Implementuje `Task.get_name`.

**Przypadki użycia:** logi, etykiety debuggera, asercje testowe.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Zwraca stan utrzymywany przez `CustomTask`.

**Przypadki użycia:** diagnostyka i logowanie wymagające dokładnego stanu.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Zwraca współdzielone anulowanie, które jest żądane, gdy to zadanie się zakończy, przez ukończenie lub anulowanie.
Jeśli zadanie zostało już rozstrzygnięte, zwrócone anulowanie jest już zgłoszone.

**Przypadki użycia**

* Przekaż je do `Task.wait(cancel)` zadania podrzędnego, aby zadanie podrzędne zatrzymało się, gdy zadanie nadrzędne się zakończy.
* Zapobiegaj osieroconym oczekiwaniom w kombinatorach i niestandardowych zadaniach.
* Zatrzymaj pracę w tle, gdy nadal potrzebny jest tylko wynik rodzica.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Nie żądaj zwróconego anulowania ręcznie.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Czeka, aż zostanie wywołane `release_complete` lub `release_cancel`. Żądanie anulowania anuluje to zadanie przez `release_cancel`.

**Przypadki użycia:** wywołujący oczekują na niestandardowe zadanie dokładnie tak samo jak na zadanie wbudowane.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Zapisuje wynik, przechodzi do stanu ukończenia i budzi oczekujących.

**Przypadki użycia**

* Ukończ, gdy operacja zewnętrzna zakończy się powodzeniem.
* Opublikuj końcową wartość ręcznego potoku.
* Zwróć wartość z niestandardowego mostu zdarzeń.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Przechodzi do stanu anulowania i budzi oczekujących. `wait()` zwraca `null`.

**Przypadki użycia**

* Zakończ niepowodzeniem operację zewnętrzną.
* Przerwij, gdy wymagany obiekt zniknie.
* Zaimplementuj niestandardowy limit czasu lub błąd walidacji.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Czeka na inne `CustomTask` bez rejestrowania anulowania wywołującego w tym zadaniu. Przekaż `self` jako `object`.

**Przypadki użycia**

* Komponuj niestandardowe zadania bez zakłócania oczekujących zadania wewnętrznego.
* Oczekuj na współdzielone zadanie z wielu niestandardowych zadań.
* Zwolnij konkretnego oczekującego za pomocą `temporary_release`.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Każde wywołanie musi być sparowane z `temporary_release`, zwykle w `finalize()`.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Zwalnia oczekiwanie utworzone przez `temporary_wait(object)`. Zwolnienie, które nastąpi przed `temporary_wait`, jest zapamiętywane, więc oczekiwanie kończy się natychmiast.

**Przypadki użycia**

* Anuluj zależność bez anulowania zadania wewnętrznego.
* Posprzątaj w `finalize()`.
* Pozwól zadaniu zakończyć się, podczas gdy jego obiekty zależne są odrzucane.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Hak czyszczenia wywoływany dokładnie raz, gdy zadanie się zakończy.

**Przypadki użycia**

* Odłącz sygnały.
* Zwolnij węzły/timery robocze.
* Zwolnij odwołania `temporary_wait`.

Nie wywołuj go bezpośrednio.

<a id="complete-example-signal-backed-custom-task"></a>

### Pełny przykład: niestandardowe zadanie oparte na sygnale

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

### Pełny przykład: komponowanie niestandardowych zadań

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

`CustomCancel` implementuje księgowanie `Cancel`. Zapewniasz:

* nazwę debugowania przekazywaną do konstruktora;
* zdarzenie, które wywołuje `request()`;
* czyszczenie w `finalize()`.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Zasady

* Wywołaj `request()`, gdy zdarzenie nastąpi. Późniejsze wywołania są ignorowane.
* `requested` jest emitowane raz.
* `finalize()` jest wywoływane dokładnie raz po żądaniu. Nie wywołuj go samodzielnie.
* Odłącz sygnały i zwolnij zasoby w `finalize()`.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Zwraca, czy anulowanie zostało zażądane.

**Przypadki użycia:** unikaj rozpoczynania nowej pracy po anulowaniu, sprawdzaj stan w testach, zabezpieczaj czyszczenie.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Zwraca nazwę przekazaną do `super(name)`.

**Przypadki użycia:** logi, etykiety debuggera, asercje testowe.

### CustomCancel.request

```gdscript
func request() -> void
```

Żąda anulowania, emituje `requested` i wywołuje `finalize()` raz.

**Przypadki użycia**

* Przycisk lub akcja wejściowa żąda anulowania.
* Obiekt odpowiedzialny za czas życia zostaje zwolniony.
* Niestandardowy protokół odbiera komunikat przerwania.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Hak czyszczenia wywoływany dokładnie raz po żądaniu.

**Przypadki użycia**

* Odłącz sygnał źródłowy.
* Zwolnij timer lub obiekt roboczy.
* Wyczyść odwołania.

Nie wywołuj go bezpośrednio.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Pełny przykład: niestandardowe anulowanie z metody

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

`MonitoredCustomTask` to `CustomTask`, które zgłasza zakleszczenia do monitora dodatku. Użyj go, gdy błąd może pozostawić zadanie w stanie oczekiwania na zawsze.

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

Wywoływane okresowo, gdy zadanie oczekuje. Zwróć `true` tylko wtedy, gdy żadne przyszłe zdarzenie nie może go zakończyć. Monitor wywołuje `release_cancel()` po tym, jak `is_indefinitely_pending()` zwróci `true` w `godot_task/monitor/confirm_frames` kolejnych sprawdzeniach (domyślnie `2`).

**Przypadki użycia**

* Wykryj zwolnionego właściciela sygnału.
* Wykryj utracony obiekt roboczy/połączenie.
* Wykryj niemożliwy stan w maszynie stanów.

Nie używaj go jako zwykłej logiki limitu czasu; użyj do tego `Cancel.timeout`.

## MonitoredCustomCancel

`MonitoredCustomCancel` to `CustomCancel`, które zgłasza zakleszczenia. Zwróć `true` z `is_indefinitely_pending()`, gdy źródło anulowania nie może już zadziałać. Monitor wywołuje `request()` po skonfigurowanej liczbie kolejnych wyników `true` (`godot_task/monitor/confirm_frames`, domyślnie `2`).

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

## Lista kontrolna dla niestandardowych implementacji

1. Wywołaj `super(name)` w `_init`.
2. Ukończ lub anuluj dokładnie raz.
3. Zaimplementuj `finalize()`.
4. Odłącz sygnały, które podłączyłeś.
5. Używaj `get_cascade_cancel()` dla zwykłych zadań podrzędnych `Task`.
6. Używaj `temporary_wait` / `temporary_release` dla zadań podrzędnych `CustomTask`.
7. Dziedzicz z wariantu monitorowanego, jeśli oczekiwanie na zawsze jest możliwe, i utrzymuj `is_indefinitely_pending()` zwracające `true` przez kolejne sprawdzenia.
8. Dodaj testy dla ścieżek ukończenia, anulowania i czyszczenia.
