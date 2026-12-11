[Powrót do indeksu dokumentacji](index.md)

<a id="recipes"></a>

# Przepisy

Konkretne wzorce dla typowych sytuacji. Sygnatury i pełne zachowanie opisano w
[dokumentacji Task](reference-task.md) i [dokumentacji Cancel](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Opakowywanie metody lub korutyny

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Użyj `Task.from_method_name(self, &"load_level")`, gdy metoda nie przyjmuje
argumentów.

<a id="wrap-a-one-shot-signal"></a>

## Opakowywanie sygnału jednorazowego

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Wynikiem jest tablica argumentów sygnału. Sprawdź stan zadania, jeśli musisz
odróżnić przekroczenie limitu czasu od zakończonego sygnału.

<a id="wait-for-a-specific-signal-argument"></a>

## Oczekiwanie na konkretny argument sygnału

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Przekazywanie anulowania do metody

Metoda może przyjmować jeden dodatkowy argument `Callable`. Wywołaj go, aby anulować zadanie.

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

## Równoległe wykonywanie niezależnych zadań

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` przerywa działanie przy pierwszym niepowodzeniu: jeśli jedno wejście zostanie anulowane, całe zagregowane zadanie również zostanie anulowane. Użyj
`all_settled`, gdy trzeba podjąć próbę dla każdego elementu.

<a id="run-everything-and-inspect-each-outcome"></a>

## Uruchamianie wszystkich zadań i sprawdzanie wyników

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

## Używanie najszybszego pomyślnego wyniku

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` ignoruje anulowane wejścia, dopóki wszystkie nie zostaną anulowane.

<a id="detect-the-first-settled-operation"></a>

## Wykrywanie pierwszej zakończonej operacji

Użyj `race`, gdy niepowodzenie również jest wynikiem. Zwycięzca jest zwracany jako `Task`.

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

## Dodawanie limitu czasu do dowolnego oczekiwania

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Preferuj to zamiast `Task.any(task, Task.delay(t))`, gdy musisz wiedzieć, że samo zadanie zostało anulowane.

<a id="cancel-a-whole-chain"></a>

## Anulowanie całego łańcucha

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

Gdy zostanie zgłoszone anulowanie, zadanie zagregowane zostaje anulowane, a kaskada zatrzymuje oczekiwania zadań podrzędnych.

<a id="sequence-ui-steps"></a>

## Sekwencjonowanie kroków interfejsu użytkownika

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Użyj `ignore_time_scale = true`, gdy interfejs użytkownika musi być animowany podczas spowolnienia lub wstrzymanego drzewa:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Rozkładanie pracy na klatki

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

`defer()` również działa, gdy praca musi tylko opuścić bieżące wywołanie zwrotne.

<a id="flatten-a-task-returning-method"></a>

## Spłaszczanie metody zwracającej zadanie

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

Bez `unwrap` wynikiem jest wewnętrzny `Task`.

<a id="build-a-task-from-configuration"></a>

## Tworzenie zadania z konfiguracji

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` akceptuje zwykłe wartości, wywoływalne, sygnały, obiekty i tablice złożone. Zobacz [normalizację INIT](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Mostkowanie API opartego na wywołaniach zwrotnych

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

## Ponawianie z opóźnieniem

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

W środowisku produkcyjnym ponawianie zwykle wymaga jawnego sprawdzenia wyniku. Zachowaj pętlę ponawiania w zwykłej korutynie i używaj zadań dla każdej próby:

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

## Migracja zagnieżdżonych wywołań zwrotnych

Przed:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

Po:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## Niestandardowa klasa zdarzeń

Gdy mostek wywołań zwrotnych nie wystarcza, użyj `CustomTask` lub `CustomCancel`. Pełne przykłady znajdziesz w [niestandardowych zadaniach i anulowaniach](reference-custom.md).

<a id="distinguish-completion-from-cancellation"></a>

## Rozróżnianie ukończenia od anulowania

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Unikanie zablokowanego niestandardowego zadania

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

W przypadku niestandardowych zadań dziedzicz z `MonitoredCustomTask` i zaimplementuj
`is_indefinitely_pending()`; zobacz [Monitorowanie](concepts.md#monitoring-and-deadlocks).
