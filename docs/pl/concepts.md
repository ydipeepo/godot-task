[Powrót do indeksu dokumentacji](index.md)

<a id="concepts"></a>

# Koncepcje

Ta strona wyjaśnia model stojący za API. Szczegóły dotyczące poszczególnych metod znajdziesz w [Dokumentacji Task](reference-task.md) i [Dokumentacji Cancel](reference-cancel.md).

## Awaitable

`Awaitable` to minimalny interfejs:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` należy wywoływać z `await`. Zwraca:

* wynik, gdy operacja została **ukończona**;
* `null`, gdy operacja została **anulowana**.

`Task` to główna implementacja. Nie implementuj `Awaitable` bezpośrednio; zamiast tego dziedzicz z [CustomTask](reference-custom.md).

<a id="task-lifecycle"></a>

## Cykl życia zadania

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

`Task` zawsze znajduje się dokładnie w jednym stanie:

| Stała | Wartość | Znaczenie | Końcowy |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Brak wyniku, żaden wywołujący nie czeka. | Nie |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Brak wyniku, co najmniej jeden wywołujący jest w `wait()`. | Nie |
| `Task.STATE_COMPLETED` | 2 | Wynik jest dostępny. | Tak |
| `Task.STATE_CANCELED` | 3 | Brak wyniku. | Tak |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Po ukończeniu lub anulowaniu zadanie nigdy się już nie zmienia. Po `await task.wait(...)` zadanie zawsze jest albo ukończone, albo anulowane.

<a id="reading-the-result"></a>

### Odczytywanie wyniku

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Ukończone zadanie może zgodnie z założeniami zwrócić `null`. Gdy `null` jest prawidłowym wynikiem, po wykonaniu `await` zawsze sprawdzaj `is_completed()` / `is_canceled()`. To samo dotyczy `all_settled()`, które zwraca tablicę obiektów `Task`, a nie surowe wartości.

<a id="inspection"></a>

### Inspekcja

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Używaj `is_pending()` zamiast ręcznego porównywania z obiema stałymi stanu oczekiwania.

<a id="cancellation"></a>

## Anulowanie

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

`Cancel` to jednokierunkowe żądanie:

```text
pending -> requested (terminal)
```

Działa kooperacyjnie. Zadanie obserwuje anulowanie przekazane do `wait()`:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Gdy obiekt anulowania żąda anulowania, a zadanie jest w stanie oczekiwania:

1. `wait()` zwraca `null`.
2. Stan zadania zmienia się na `STATE_CANCELED`.
3. Wszelkie zasoby należące do zadania są finalizowane.

Jeśli zadanie jest już ukończone, przekazanie już zgłoszonego anulowania nie odrzuca wyniku; `wait()` natychmiast zwraca zapisany wynik.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### Anulowanie jest częścią zadania, a nie tylko oczekiwania

Anulowanie oczekiwania anuluje zadanie. Jest to zamierzone: anulowany `Task` to rozstrzygnięta wartość, którą inne zadania mogą obserwować. Oznacza to również, że zadania nie należy używać ponownie po anulowaniu jego oczekiwania.

<a id="combining-cancellation-sources"></a>

### Łączenie źródeł anulowania

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

Puste `Cancel.merged()` jest już zgłoszone. `Cancel.merged(a, b)` jest zgłaszane, gdy tylko dowolne wejście zostanie zgłoszone.

<a id="propagating-cancellation-through-a-chain"></a>

### Propagowanie anulowania przez łańcuch

Gdy zadanie oczekuje na inne zadanie i powinno zatrzymać zadanie podrzędne, gdy zadanie nadrzędne zostanie rozstrzygnięte, użyj `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Zwrócone anulowanie jest zgłaszane, gdy zadanie nadrzędne zakończy się **lub** zostanie anulowane. Zapobiega to osieroconym oczekiwaniom zadań podrzędnych, gdy potrzebna jest tylko jedna gałąź kompozycji.

W przypadku zadania niestandardowego, które oczekuje na inny `CustomTask`, użyj `temporary_wait(self)` / `temporary_release(self)` zamiast `wait()`. Zobacz [Zadania niestandardowe i anulowania](reference-custom.md).

<a id="task-sources"></a>

## Źródła zadań

<a id="completed-canceled-and-never"></a>

### Ukończone, anulowane i nigdy niekończące się

| Fabryka | Stan | Wynik |
| --- | --- | --- |
| `Task.completed(value)` | Ukończone | `value` |
| `Task.canceled()` | Anulowane | `null` |
| `Task.never()` | Oczekujące | Nigdy nie kończy się bez `Cancel` |
| `Task.with_operators()` | Oczekujące | Rozstrzygane przez zwrócone obiekty callable |

`Task.with_operators()` zwraca `[task, complete, cancel]`. Wywołaj dokładnie jedno z `complete` lub `cancel` i zrób to tylko raz.

<a id="methods-and-coroutines"></a>

### Metody i korutyny

`Task.from_method` / `from_method_name` wywołują metodę i używają jej wartości zwracanej jako wyniku. Metoda może być korutyną (użyj w niej `await`).

Jeśli metoda przyjmuje dodatkowy `Callable` jako ostatni argument, zadanie przekazuje swój obiekt callable anulowania:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Warianty z przypisanymi argumentami dołączają podane argumenty na początku:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Sygnały

Zadanie oparte na sygnale kończy się przy następnej emisji. Jego wynikiem jest `Array` argumentów sygnału:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Warianty z filtrem czekają na pasującą emisję:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* Rozmiar filtra musi odpowiadać liczbie argumentów sygnału.
* `Task.SKIP` / `Cancel.SKIP` pasuje do dowolnej wartości tego argumentu.
* Bez filtrów wygrywa pierwsza emisja.

<a id="delay-and-frame-boundaries"></a>

### Opóźnienia i granice klatek

| Fabryka | Kończy się | Wynik |
| --- | --- | --- |
| `Task.delay(t)` | Po `t` sekundach | `t` |
| `Task.defer()` | Na końcu bieżącej kolejki odroczonej | `null` |
| `Task.defer_idle_frame()` | Na początku następnej klatki bezczynności | delta procesu |
| `Task.defer_idle()` | Na końcu następnej klatki bezczynności | delta procesu |
| `Task.defer_physics_frame()` | Na początku następnej klatki fizyki | delta fizyki |
| `Task.defer_physics()` | Na końcu następnej klatki fizyki | delta fizyki |

`Task.delay` z ujemnym limitem czasu zwraca anulowane zadanie; zero kończy się natychmiast z `0.0`. Parametry `ignore_pause` i `ignore_time_scale` są przekazywane do bazowego `SceneTreeTimer`.

<a id="resource-loads-and-http"></a>

### Ładowanie zasobów i HTTP

`Task.load` używa wątku roboczego i kończy się załadowanym zasobem. `Task.http_*` używa `HTTPRequest` i kończy się słownikiem wyniku:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Oba anulują się w przypadku niepowodzenia. Kody błędów HTTP, takie jak `404`, nadal kończą się treścią odpowiedzi; zadanie anulują wyłącznie błędy żądania i przekroczenia limitu czasu.

<a id="composition-semantics"></a>

## Semantyka kompozycji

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

Kończy się, gdy **wszystkie** wejścia się ukończą. Wynikiem jest `Array` w kolejności wejść. Anuluje się, gdy dowolne wejście zostanie anulowane. Puste wejście kończy się z `[]`.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Kończy się, gdy **wszystkie** wejścia zostaną rozstrzygnięte, niezależnie od tego, czy zostały ukończone, czy anulowane. Wynikiem jest `Array` obiektów `Task`. Puste wejście kończy się z `[]`.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Kończy się wynikiem **pierwszego ukończonego** wejścia. Anuluje się, gdy wszystkie wejścia zostaną anulowane. Puste wejście anuluje się natychmiast.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Kończy się, gdy dowolne wejście zostanie rozstrzygnięte, w tym wejście anulowane. Wynikiem jest rozstrzygnięte wejście jako `Task`, a nie jego surowa wartość. Puste wejście pozostaje w stanie oczekiwania na zawsze.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Różnica względem `any`: `any` czeka na **ukończoną** wartość i ignoruje anulowane wejścia, dopóki wszystkie się nie anulują; `race` przyjmuje pierwsze **rozstrzygnięte** wejście, nawet anulowane.

<a id="count-and-index"></a>

### count i index

`count` kończy się liczbą ukończonych wejść po rozstrzygnięciu wszystkich wejść. `index` kończy się liczonym od zera indeksem pierwszego ukończonego wejścia i anuluje się, jeśli wszystkie wejścia zostaną anulowane.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Podsumowanie pustego wejścia

| Fabryka | Zachowanie przy pustym wejściu |
| --- | --- |
| `all` | kończy się z `[]` |
| `all_settled` | kończy się z `[]` |
| `any` | anulowane |
| `race` | oczekuje na zawsze |
| `count` | kończy się z `0` |
| `index` | anulowane |
| `Cancel.merged` | zgłaszane natychmiast |

<a id="init-normalization"></a>

## Normalizacja INIT

`Task.from(...)` normalizuje swoje argumenty według następującego priorytetu. Niższe wiersze mają niższy priorytet.

| INIT | Kierowanie |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name`, jeśli metoda istnieje; w przeciwnym razie `from_filtered_signal_name`, jeśli sygnał istnieje |
| `Object, String` | `from_method_name`, jeśli metoda istnieje; w przeciwnym razie `from_signal_name`, jeśli sygnał istnieje |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | opakowuje zadanie; już anulowane zadanie staje się anulowane |
| `Object` | `from_method_name(object, &"wait")`, jeśli ma `wait()`; w przeciwnym razie `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Zwykła wartość | `completed(value)` |

`Task.then(...)` stosuje tę samą zasadę, ale kieruje do odpowiednich metod `then_*`.

`Cancel.from(...)` ma własną normalizację:

| INIT | Kierowanie |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | opakowuje go; już zgłoszone anulowanie staje się zgłoszone |
| `Object` | `from_signal_name(object, &"completed")` |
| Puste | `canceled()` |
| Cokolwiek innego | zgłoszone anulowanie (oraz komunikat o błędzie) |

<a id="monitoring-and-deadlocks"></a>

## Monitorowanie i zakleszczenia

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

Niestandardowe zadania i anulowania, które mogą oczekiwać w nieskończoność, powinny dziedziczyć z `MonitoredCustomTask` / `MonitoredCustomCancel` i implementować `is_indefinitely_pending()`.

Dodatek sprawdza oczekujące monitorowane obiekty raz na klatkę. Zakleszczenie jest potwierdzane dopiero po tym, jak `is_indefinitely_pending()` zwróci `true` podczas `godot_task/monitor/confirm_frames` kolejnych sprawdzeń (domyślnie `2`). Po potwierdzeniu:

* monitorowane zadanie jest anulowane przez `release_cancel()`;
* monitorowane anulowanie jest zgłaszane przez `request()`.

Po wykryciu monitor może wykonać w tej samej klatce do `godot_task/monitor/max_recursion` dodatkowych patroli, aby rozstrzygnąć zadania zależne od zakleszczonego zadania.

Monitorowanie jest kontrolowane przez ustawienia projektu `godot_task/monitor/*`. To siatka bezpieczeństwa na wypadek błędów, a nie normalny mechanizm przepływu sterowania.

<a id="errors-and-debug-settings"></a>

## Błędy i ustawienia debugowania

Metody fabrykujące sprawdzają swoje dane wejściowe. W przypadku błędu wypisują komunikat dodatku (chyba że włączono `godot_task/debug/suppress_error_message`) i zwracają anulowane zadanie/anulowanie zamiast zgłaszać wyjątek.

Ścisła walidacja metod i sygnałów może wcześnie odrzucić sygnatury:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Klasy wewnętrzne

Klasy i pliki, których nazwy zaczynają się od podkreślenia (na przykład `_Autoload.gd`, `_Completed.gd`, `_From*.gd`), są szczegółami implementacji. Zamiast nich używaj publicznych fabryk i klas bazowych do rozszerzania.
