[Zurück zum Dokumentationsindex](index.md)

<a id="recipes"></a>

# Rezepte

Konkrete Muster für häufige Situationen. Signaturen und das vollständige Verhalten findest du in der [Task-Referenz](reference-task.md) und der [Cancel-Referenz](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Eine Methode oder Coroutine umschließen

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Verwende `Task.from_method_name(self, &"load_level")`, wenn die Methode keine Argumente entgegennimmt.

<a id="wrap-a-one-shot-signal"></a>

## Ein einmaliges Signal umschließen

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Das Ergebnis ist ein Array von Signalargumenten. Prüfe den Task-Status, wenn du einen Timeout von einem abgeschlossenen Signal unterscheiden musst.

<a id="wait-for-a-specific-signal-argument"></a>

## Auf ein bestimmtes Signalargument warten

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Abbruch für eine Methode bereitstellen

Eine Methode kann ein zusätzliches `Callable`-Argument akzeptieren. Rufe es auf, um den Task abzubrechen.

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

## Unabhängige Arbeit parallel ausführen

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` schlägt schnell fehl: Wenn eine Eingabe abbricht, bricht das Aggregat ab. Verwende `all_settled`, wenn jeder Eintrag versucht werden muss.

<a id="run-everything-and-inspect-each-outcome"></a>

## Alles ausführen und jedes Ergebnis prüfen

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

## Das schnellste erfolgreiche Ergebnis verwenden

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` ignoriert abgebrochene Eingaben, bis alle abgebrochen sind.

<a id="detect-the-first-settled-operation"></a>

## Den ersten erledigten Vorgang erkennen

Verwende `race`, wenn ein Fehler ebenfalls ein Ergebnis ist. Der Gewinner wird als `Task` zurückgegeben.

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

## Einem beliebigen Warten einen Timeout hinzufügen

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Bevorzuge dies gegenüber `Task.any(task, Task.delay(t))`, wenn du wissen musst, dass der Task selbst abgebrochen wurde.

<a id="cancel-a-whole-chain"></a>

## Eine ganze Kette abbrechen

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

Wenn das Cancel den Abbruch anfordert, wird der aggregierte Task abgebrochen, und die Kaskade stoppt die ausstehenden Wartezeiten der untergeordneten Tasks.

<a id="sequence-ui-steps"></a>

## UI-Schritte sequenzieren

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Verwende `ignore_time_scale = true`, wenn die UI während Zeitlupe oder eines pausierten Szenenbaums animiert werden muss:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Arbeit über Frames verteilen

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

`defer()` funktioniert auch, wenn die Arbeit nur den aktuellen Callback verlassen muss.

<a id="flatten-a-task-returning-method"></a>

## Eine Methode, die einen Task zurückgibt, abflachen

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

Ohne `unwrap` ist das Ergebnis der innere `Task`.

<a id="build-a-task-from-configuration"></a>

## Einen Task aus einer Konfiguration erstellen

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` akzeptiert einfache Werte, Callables, Signale, Objekte und zusammengesetzte Arrays. Siehe [INIT-Normalisierung](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Eine Callback-API überbrücken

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

## Mit Backoff wiederholen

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

Ein produktiver Retry erfordert normalerweise eine explizite Ergebnisprüfung. Behalte die Retry-Schleife in einer normalen Coroutine und verwende Tasks für jeden Versuch:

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

## Callback-Verschachtelung migrieren

Vorher:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

Nachher:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## Benutzerdefinierte Ereignisklasse

Wenn eine Callback-Brücke nicht ausreicht, verwende `CustomTask` oder `CustomCancel`. Vollständige Beispiele findest du unter [Benutzerdefinierte Tasks und Cancels](reference-custom.md).

<a id="distinguish-completion-from-cancellation"></a>

## Abschluss von Abbruch unterscheiden

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Einen hängenden benutzerdefinierten Task vermeiden

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

Leite benutzerdefinierte Tasks von `MonitoredCustomTask` ab und implementiere `is_indefinitely_pending()`; siehe [Überwachung](concepts.md#monitoring-and-deadlocks).
