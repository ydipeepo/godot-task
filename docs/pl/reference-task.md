[Powrót do indeksu dokumentacji](index.md)

<a id="task-reference"></a>

# Dokumentacja referencyjna Task

`Task` to `Awaitable` reprezentujący wartość ustalaną w przyszłości wraz z kooperacyjnym źródłem anulowania. Model stanów opisano w [Koncepcjach](concepts.md).

```gdscript
var result: Variant = await task.wait(cancel)
```

Po powrocie z `wait()` zadanie zawsze jest ukończone albo anulowane. Ukończone zadanie zwraca swój wynik; anulowane zadanie zwraca `null`.

<a id="constants"></a>

## Stałe

| Stała | Przeznaczenie |
| --- | --- |
| `Task.STATE_PENDING` | Oczekuje; brak oczekujących. |
| `Task.STATE_PENDING_WITH_WAITERS` | Oczekuje; co najmniej jeden oczekujący. |
| `Task.STATE_COMPLETED` | Ukończone; wynik dostępny. |
| `Task.STATE_CANCELED` | Anulowane; brak wyniku. |
| `Task.SKIP` | Symbol wieloznaczny dla argumentów filtrowanego sygnału. |

<a id="method-index"></a>

## Indeks metod

| Metoda | Zwraca | Typowy przypadek użycia |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Opakuj znaną wartość. |
| [canceled](#taskcanceled) | `Task` | Reprezentuj niepowodzenie lub natychmiastowe anulowanie. |
| [never](#tasknever) | `Task` | Utrzymuj gałąź w stanie oczekiwania, aż nadejdzie anulowanie. |
| [with_operators](#taskwith_operators) | `Array` | Połącz ukończenie przez callback/ręcznie. |
| [from_method_name](#taskfrom_method_name) | `Task` | Oczekuj na metodę lub korutynę według nazwy. |
| [from_method](#taskfrom_method) | `Task` | Oczekuj na `Callable` lub lambdę. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Oczekuj na nazwaną metodę z ustalonymi argumentami. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | To samo, z argumentami w tablicy. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Oczekuj na obiekt wywoływalny z ustalonymi argumentami. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | To samo, z argumentami w tablicy. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Oczekuj na nazwany sygnał. |
| [from_signal](#taskfrom_signal) | `Task` | Oczekuj na wartość `Signal`. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Oczekuj na emisję pasującego sygnału. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | To samo, z filtrem w tablicy. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Oczekuj na pasujący `Signal`. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | To samo, z filtrem w tablicy. |
| [from](#taskfrom) | `Task` | Znormalizuj dynamiczną wartość INIT. |
| [from_v](#taskfrom_v) | `Task` | To samo, z INIT w tablicy. |
| [then_method_name](#taskthen_method_name) | `Task` | Kontynuuj za pomocą nazwanej metody. |
| [then_method](#taskthen_method) | `Task` | Kontynuuj za pomocą obiektu wywoływalnego. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Kontynuuj za pomocą powiązanej nazwanej metody. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | To samo, z argumentami w tablicy. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Kontynuuj za pomocą powiązanego obiektu wywoływalnego. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | To samo, z argumentami w tablicy. |
| [then](#taskthen) | `Task` | Znormalizuj dynamiczną kontynuację. |
| [then_v](#taskthen_v) | `Task` | To samo, z kontynuacją w tablicy. |
| [all](#taskall) | `Task` | Czekaj na wszystkie wyniki. |
| [all_v](#taskall_v) | `Task` | To samo, z tablicą. |
| [all_settled](#taskall_settled) | `Task` | Czekaj na wszystkie rozstrzygnięcia. |
| [all_settled_v](#taskall_settled_v) | `Task` | To samo, z tablicą. |
| [any](#taskany) | `Task` | Czekaj na pierwszy ukończony wynik. |
| [any_v](#taskany_v) | `Task` | To samo, z tablicą. |
| [race](#taskrace) | `Task` | Czekaj na pierwsze rozstrzygnięte zadanie. |
| [race_v](#taskrace_v) | `Task` | To samo, z tablicą. |
| [count](#taskcount) | `Task` | Policz ukończone dane wejściowe. |
| [count_v](#taskcount_v) | `Task` | To samo, z tablicą. |
| [index](#taskindex) | `Task` | Indeks pierwszego ukończonego wejścia. |
| [index_v](#taskindex_v) | `Task` | To samo, z tablicą. |
| [delay](#taskdelay) | `Task` | Uśpij na określoną liczbę sekund. |
| [defer](#taskdefer) | `Task` | Wznów na końcu odroczonej kolejki. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Wznów na początku następnej klatki bezczynności. |
| [defer_idle](#taskdefer_idle) | `Task` | Wznów na końcu następnej klatki bezczynności. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Wznów na początku następnej klatki fizyki. |
| [defer_physics](#taskdefer_physics) | `Task` | Wznów na końcu następnej klatki fizyki. |
| [unwrap](#taskunwrap) | `Task` | Spłaszcz zagnieżdżone wyniki awaitable. |
| [load](#taskload) | `Task` | Wczytaj zasób w wątku roboczym. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | Oczekuj na `all_v` w jednym wywołaniu. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | Oczekuj na `all_settled_v` w jednym wywołaniu. |
| [wait_any_v](#taskwait_any_v) | `Variant` | Oczekuj na `any_v` w jednym wywołaniu. |
| [wait_race_v](#taskwait_race_v) | `Variant` | Oczekuj na `race_v` w jednym wywołaniu. |
| [wait_count_v](#taskwait_count_v) | `Variant` | Oczekuj na `count_v` w jednym wywołaniu. |
| [wait_index_v](#taskwait_index_v) | `Variant` | Oczekuj na `index_v` w jednym wywołaniu. |
| [wait_delay](#taskwait_delay) | `Variant` | Oczekuj na `delay` w jednym wywołaniu. |
| [wait_defer](#taskwait_defer) | `Variant` | Oczekuj na `defer` w jednym wywołaniu. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | Oczekuj na `defer_idle_frame` w jednym wywołaniu. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | Oczekuj na `defer_idle` w jednym wywołaniu. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | Oczekuj na `defer_physics_frame` w jednym wywołaniu. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | Oczekuj na `defer_physics` w jednym wywołaniu. |
| [wait](#taskwait) | `Variant` | Oczekuj na to zadanie. |
| [is_pending](#taskis_pending) | `bool` | Sprawdź stan oczekiwania. |
| [is_completed](#taskis_completed) | `bool` | Sprawdź stan ukończenia. |
| [is_canceled](#taskis_canceled) | `bool` | Sprawdź stan anulowania. |
| [get_state](#taskget_state) | `int` | Odczytaj dokładną stałą stanu. |
| [get_name](#taskget_name) | `StringName` | Odczytaj nazwę debugową. |

<a id="creation"></a>

## Tworzenie

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Tworzy już ukończone zadanie.

**Przypadki użycia**

* Zwróć wartość synchroniczną z funkcji, która w przeciwnym razie zwraca `Task`.
* Zainicjuj łańcuch `then`.
* Podaj wartość domyślną lub zapasową.
* Pisz testy, które nie muszą czekać.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Tworzy już anulowane zadanie. `wait()` zwraca `null`.

**Przypadki użycia**

* Reprezentuj nieudaną walidację lub niedostępną operację.
* Przerwij łańcuch wcześniej.
* Testuj ścieżki anulowania.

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

Tworzy zadanie, które nigdy nie kończy się samoistnie.

**Przypadki użycia**

* Utrzymuj gałąź w stanie oczekiwania, aż inne źródło ją anuluje.
* Testuj zachowanie limitu czasu i anulowania.
* Zajmij zastępcze miejsce w kompozycji.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Zwraca `[task, complete: Callable, cancel: Callable]`.

**Przypadki użycia**

* Opakuj API, które zgłasza ukończenie przez wywołanie zwrotne.
* Pozwól narzędziu edytora ręcznie ukończyć zadanie.
* Zbuduj niestandardowy pomost zdarzeń bez klasy.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Wywołaj dokładnie jedno z `complete` / `cancel`, tylko raz.

<a id="methods-and-callables"></a>

## Metody i obiekty wywoływalne

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Wywołuje nazwaną metodę i używa jej wartości zwracanej jako wyniku. Metoda z jednym dodatkowym argumentem `Callable` otrzymuje wywoływalny obiekt anulowania zadania.

**Przypadki użycia**

* Opakuj istniejącą korutynę, taką jak `load_level()`.
* Zastosuj się do powszechnej konwencji metody `wait()` (nazwa domyślna).
* Przekształć długo działającą metodę w wartość, którą można łączyć w kompozycje.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Wywołuje bezpośrednio `Callable`.

**Przypadki użycia**

* Użyj wbudowanej lambdy.
* Opakuj obiekt wywoływalny przechowywany w zmiennej.
* Unikaj przechowywania referencji do obiektu, gdy obiekt wywoływalny już ją zawiera.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Wywołuje nazwaną metodę z argumentami dołączonymi na początku.

**Przypadki użycia**

* Użyj ponownie metody sparametryzowanej.
* Częściowe zastosowanie (`load("a")`, `load("b")`).
* Skróć miejsce wywołania w kompozycji.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Wariant niewarargowy dla tablicy argumentów. Użyj go, gdy argumenty są budowane dynamicznie.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Wywołuje obiekt wywoływalny z argumentami dołączonymi na początku.

**Przypadki użycia**

* Powiąż odbiorcę i argumenty z lambdą.
* Przekształć ogólny obiekt wywoływalny w operację bezargumentową.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Wariant niewarargowy dla tablicy argumentów.

<a id="signals"></a>

## Sygnały

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Oczekuje na następną emisję nazwanego sygnału. Wynikiem jest `Array` argumentów sygnału.

**Przypadki użycia**

* Oczekuj na jednorazowe powiadomienie.
* Oczekuj na sygnał ukończenia UI/animacji/dźwięku.
* Zastosuj się do konwencji sygnału `completed` (nazwa domyślna).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Oczekuje na wartość `Signal`.

**Przypadki użycia**

* Obiekt wywołujący ma już obiekt sygnału.
* Przekaż sygnał przez ogólne API.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Oczekuje na emisję sygnału, której argumenty pasują do filtra.

**Przypadki użycia**

* Czekaj na konkretny identyfikator encji.
* Czekaj na określone przejście stanu.
* Ignoruj niepowiązane emisje.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Wariant niewarargowy dla tablicy filtrów.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Wariant filtrowany, który przyjmuje wartość `Signal`.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Wariant niewarargowy dla tablicy filtrów.

<a id="normalization"></a>

## Normalizacja

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Normalizuje dynamiczną wartość INIT do zadania. Zobacz [tabelę INIT](concepts.md#init-normalization).

**Przypadki użycia**

* Zbuduj ogólne API, które akceptuje wartość, obiekt wywoływalny, sygnał lub zadanie.
* Deserializuj konfigurację do źródła zadania.
* Obsłuż opisy zadań dostarczane przez wtyczki.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

Wariant niewarargowy metody `from`.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Kontynuacje

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Uruchamia nazwaną metodę po ukończeniu tego zadania.

**Przypadki użycia**

* Sekwencyjny potok: wczytaj → przetwórz → zastosuj.
* Przetwórz wynik bez zagnieżdżania oczekiwań.
* Zachowaj każdy krok jako nazwaną metodę.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Jeśli to zadanie zostanie anulowane, kontynuacja nie zostanie wywołana, a zwrócone zadanie zostanie anulowane.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Uruchamia obiekt wywoływalny po ukończeniu tego zadania.

**Przypadki użycia**

* Transformacja wbudowana.
* Przekształć wynik w inny kształt.
* Uruchom korutynę, która potrzebuje poprzedniego wyniku.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Uruchamia nazwaną metodę z argumentami dołączonymi na początku po ukończeniu.

**Przypadki użycia**

* Użyj ponownie sparametryzowanej metody przetwarzania końcowego.
* Przekaż konfigurację do następnego kroku.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Wariant niewarargowy dla tablicy argumentów.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Uruchamia obiekt wywoływalny z argumentami dołączonymi na początku po ukończeniu.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Wariant niewarargowy dla tablicy argumentów.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normalizuje dynamiczną kontynuację. Przyjmuje wartość, zadanie, obiekt z metodą `wait()`, obiekt wywoływalny lub opis złożony.

**Przypadki użycia**

* Buduj potoki z danych.
* Kontynuuj zwykłą wartością, gdy nie trzeba wykonywać pracy.
* Skieruj do odpowiedniego wariantu `then_*`.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

Wariant niewarargowy metody `then`.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Kombinatory

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Oczekuje na ukończenie wszystkich danych wejściowych. Wynik: `Array` wyników w kolejności wejściowej. Anuluje się, gdy którekolwiek wejście zostanie anulowane. Puste wejście kończy się z `[]`.

**Przypadki użycia**

* Uruchamiaj niezależną pracę równolegle.
* Wczytaj kilka zasobów przed wejściem do sceny.
* Zbierz wyniki z wielu usług.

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

Wariant niewarargowy metody `all`.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Oczekuje na rozstrzygnięcie wszystkich danych wejściowych, niezależnie od tego, czy zostały ukończone, czy anulowane. Wynik: `Array` obiektów `Task`. Nigdy nie anuluje się z powodu danych wejściowych.

**Przypadki użycia**

* Wykonaj wszystkie kroki czyszczenia lub walidacji, nawet jeśli niektóre zakończą się niepowodzeniem.
* Zgłoś powodzenie/niepowodzenie dla każdego elementu.
* Sprawdź niepowodzenia bez przerywania partii.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Wariant niewarargowy metody `all_settled`.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Kończy się wynikiem pierwszego **ukończonego** wejścia. Anuluje się, gdy wszystkie wejścia zostaną anulowane. Puste wejście anuluje się.

**Przypadki użycia**

* Wybierz najszybszą udaną odpowiedź.
* Wypróbuj kilka serwerów lustrzanych lub pamięci podręcznych.
* Poczekaj na jeden z kilku alternatywnych sygnałów.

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

Wariant niewarargowy metody `any`.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Kończy się, gdy pierwsze wejście **zostanie rozstrzygnięte**, nawet jeśli to wejście zostało anulowane. Wynikiem jest rozstrzygnięte wejście jako `Task`. Puste wejście pozostaje w stanie oczekiwania na zawsze.

**Przypadki użycia**

* Wykryj, która operacja zakończyła się pierwsza, w tym niepowodzenie.
* Zaimplementuj wzorzec „pierwszy się kończy”, w którym niepowodzenie również jest informacją.
* Połącz z `Cancel.timeout`, gdy oczekujący pusty wyścig musi być ograniczony.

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

Wariant niewarargowy metody `race`.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Oczekuje na rozstrzygnięcie wszystkich danych wejściowych i zwraca liczbę ukończonych danych wejściowych.

**Przypadki użycia**

* Zgłoś, ile z N operacji zakończyło się powodzeniem.
* Oceń częściowy sukces.
* Agreguj wyniki partii bez przechowywania każdego zadania.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

Wariant niewarargowy metody `count`.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Kończy się indeksem liczonym od zera pierwszego ukończonego wejścia. Anuluje się, jeśli wszystkie wejścia zostaną anulowane. Puste wejście anuluje się.

**Przypadki użycia**

* Dowiedz się, która alternatywa zakończyła się powodzeniem.
* Wybierz pasujący zasób lub punkt końcowy według pozycji.
* Zdiagnozuj, który sygnał wywołano pierwszy.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Wariant niewarargowy metody `index`.

<a id="timing"></a>

## Czas

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Oczekuje przez `timeout` sekund. Wynikiem jest `timeout`. Ujemne limity czasu anulują; zero kończy się natychmiast z `0.0`.

**Przypadki użycia**

* Tempo: czasy odnowienia, opóźnienia animacji, opóźnienie ponownych prób.
* Zapewnij wartość zapasową po limicie czasu za pomocą `Task.any`.
* Anuluj oczekiwane zadanie za pomocą `Cancel.timeout`.
* Opóźnij kontynuację potoku.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Kończy się na końcu bieżącej odroczonej kolejki wywołań. Wynik: `null`.

**Przypadki użycia**

* Pozwól bieżącemu sygnałowi/wywołaniu zwrotnemu zakończyć się przed kontynuowaniem.
* Unikaj ponownego wejścia do kontenera w trakcie jego modyfikacji.
* Podziel długą pętlę synchroniczną na tury.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Kończy się na początku następnej klatki bezczynności. Wynik: delta procesu.

**Przypadki użycia**

* Poczekaj na jedną wyrenderowaną klatkę.
* Zsynchronizuj z elementami wizualnymi sterowanymi przez `_process`.
* Pomiary czasu w testach.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Kończy się na końcu następnej klatki bezczynności. Wynik: delta procesu.

**Przypadki użycia**

* Poczekaj, aż całe przetwarzanie bezczynności dla klatki zostanie wykonane.
* Odrocz pracę do momentu ustabilizowania aktualizacji układu/animacji.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Kończy się na początku następnej klatki fizyki. Wynik: delta fizyki.

**Przypadki użycia**

* Zsynchronizuj z przetwarzaniem fizyki.
* Zmierz czas klatki fizyki.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Kończy się na końcu następnej klatki fizyki. Wynik: delta fizyki.

**Przypadki użycia**

* Poczekaj na rozwiązanie fizyki przed kontynuowaniem.
* Odrocz zmiany do czasu zakończenia wywołań zwrotnych fizyki.

<a id="results"></a>

## Wyniki

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Odpakowuje zagnieżdżone wyniki `Awaitable`. `0` opakowuje bieżące zadanie bez odpakowywania; ujemna głębokość anuluje.

**Przypadki użycia**

* Metoda zwraca `Task`, a obiekt wywołujący chce uzyskać jego wartość.
* Spłaszcz zagnieżdżone kompozycje.
* Znormalizuj heterogeniczne API.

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

Wczytuje zasób w wątku roboczym. Kończy się zasobem lub anuluje w przypadku błędu.

**Przypadki użycia**

* Wczytuj sceny/zasoby bez blokowania głównego wątku.
* Wczytaj kilka zasobów równolegle za pomocą `all`.
* Wstępnie wczytaj zasoby przed przejściem.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

Fabryki HTTP współdzielą ten sam format wyniku:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Ujemny limit czasu anuluje; `0` oznacza brak limitu czasu. Kody statusu błędu, takie jak `404`, nadal kończą się odpowiedzią; tylko błędy żądania i limity czasu anulują.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Przypadki użycia:** pobieranie danych JSON/API, odpytywanie punktu końcowego, pobieranie pliku.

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

**Przypadki użycia:** sprawdź, czy zasób istnieje, odczytaj nagłówki bez pobierania treści.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Przypadki użycia:** wyślij formularz, utwórz zasób, wyślij JSON (`body` jako ciąg znaków).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Przypadki użycia:** zastąp zasób, prześlij pełny dokument.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Przypadki użycia:** usuń zasób, wyślij treść wraz z żądaniem usunięcia.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Przypadki użycia:** odkryj dozwolone metody (preflight w stylu CORS), sprawdź możliwości API.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Przypadki użycia:** częściowo zaktualizuj zasób, wyślij minimalny dokument zmian.

<a id="wait-helpers"></a>

## Pomocniki oczekiwania

Tworzą zadanie i oczekują na nie w jednym wywołaniu. Każdy przyjmuje opcjonalny argument końcowy `cancel: Cancel`. Używaj ich, gdy nie musisz sprawdzać zadania później; utwórz zadanie jawnie, gdy potrzebujesz `is_completed()` / `is_canceled()`.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Oczekuje na `all_v`. Zwraca tablicę wyników lub `null`, jeśli anulowano.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Oczekuje na `all_settled_v`. Zwraca tablicę zadań lub `null`, jeśli anulowano.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Oczekuje na `any_v`. Zwraca pierwszy ukończony wynik lub `null`, jeśli anulowano.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Oczekuje na `race_v`. Zwraca pierwsze rozstrzygnięte zadanie lub `null`, jeśli zewnętrzne oczekiwanie zostanie anulowane.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Oczekuje na `count_v`. Zwraca liczbę ukończonych lub `null`, jeśli anulowano.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Oczekuje na `index_v`. Zwraca indeks pierwszego ukończonego lub `null`, jeśli anulowano.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Oczekuje na `delay`. Zwraca wartość opóźnienia lub `null`, jeśli anulowano.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Oczekuje na `defer`. Zwraca `null` niezależnie od tego, czy zakończono, czy anulowano; użyj bezpośrednio `Task.defer()`, jeśli musisz rozróżnić.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Oczekuje na `defer_idle_frame`. Zwraca deltę procesu lub `null`, jeśli anulowano.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Oczekuje na `defer_idle`. Zwraca deltę procesu lub `null`, jeśli anulowano.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Oczekuje na `defer_physics_frame`. Zwraca deltę fizyki lub `null`, jeśli anulowano.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Oczekuje na `defer_physics`. Zwraca deltę fizyki lub `null`, jeśli anulowano.

<a id="inspection"></a>

## Sprawdzanie

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Oczekuje, aż zadanie zostanie rozstrzygnięte. Zwraca wynik lub `null`, jeśli anulowano.

**Przypadki użycia**

* Odczytaj wynik sygnału/metody.
* Dołącz do kompozycji.
* Zastosuj limit czasu lub anulowanie zewnętrzne.

Musi być używane z `await`. Jeśli zadanie jest już rozstrzygnięte, zwraca natychmiast.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true`, dopóki zadanie nie jest ani ukończone, ani anulowane.

**Przypadki użycia**

* Unikaj rozpoczynania zduplikowanej pracy.
* Zdecyduj, czy zadanie nadal potrzebuje źródła anulowania.
* Sprawdź stan początkowy w testach.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true`, gdy wynik jest dostępny.

**Przypadki użycia**

* Odróżnij ukończony wynik `null` od anulowania.
* Sprawdź zadanie po przebudzeniu.
* Zweryfikuj wynik partii.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true`, gdy zadanie zostało anulowane.

**Przypadki użycia**

* Zgłoś limit czasu/niepowodzenie.
* Rozgałęź logikę czyszczenia.
* Sprawdź anulowanie w testach.

### Task.get_state

```gdscript
func get_state() -> int
```

Zwraca jedną ze stałych `Task.STATE_*`.

**Przypadki użycia**

* Logowanie i diagnostyka.
* Rozróżnianie obu stanów oczekiwania.
* Kod protokołu, który serializuje stan.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Zwraca nazwę debugową, taką jak `&"Task.delay"`. Nazwa nie jest unikalna.

**Przypadki użycia**

* Komunikaty dziennika.
* Etykiety debuggera.
* Asercje testowe.
