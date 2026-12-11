[Terug naar de documentatie-index](index.md)

<a id="recipes"></a>

# Recepten

Concrete patronen voor veelvoorkomende situaties. Voor methodehandtekeningen en volledig gedrag, zie
de [Task-referentie](reference-task.md) en [Cancel-referentie](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Een methode of coroutine wrappen

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Gebruik `Task.from_method_name(self, &"load_level")` wanneer de methode geen
argumenten heeft.

<a id="wrap-a-one-shot-signal"></a>

## Een eenmalig signaal wrappen

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Het resultaat is een array met signaalargumenten. Controleer de status van de taak als je een
time-out wilt onderscheiden van een voltooid signaal.

<a id="wait-for-a-specific-signal-argument"></a>

## Wachten op een specifiek signaalargument

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Een methode annuleerbaar maken

Een methode kan één extra `Callable`-argument accepteren. Roep het aan om de taak te annuleren.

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

## Onafhankelijk werk parallel uitvoeren

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` faalt snel: als één invoer wordt geannuleerd, wordt de samengestelde taak geannuleerd. Gebruik
`all_settled` wanneer elk item geprobeerd moet worden.

<a id="run-everything-and-inspect-each-outcome"></a>

## Alles uitvoeren en elke uitkomst inspecteren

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

## Het snelste geslaagde resultaat gebruiken

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` negeert geannuleerde invoeritems totdat ze allemaal zijn geannuleerd.

<a id="detect-the-first-settled-operation"></a>

## De eerste afgeronde bewerking detecteren

Gebruik `race` wanneer falen ook een resultaat is. De winnaar wordt geretourneerd als een `Task`.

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

## Een time-out toevoegen aan elke wachtactie

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Geef hier de voorkeur aan boven `Task.any(task, Task.delay(t))` wanneer je moet weten dat de
taak zelf is geannuleerd.

<a id="cancel-a-whole-chain"></a>

## Een hele keten annuleren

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

Wanneer de cancel dit aanvraagt, wordt de samengestelde taak geannuleerd en stopt de cascade
de nog wachtende onderliggende taken.

<a id="sequence-ui-steps"></a>

## UI-stappen sequentiëren

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Gebruik `ignore_time_scale = true` wanneer de UI moet animeren tijdens slow motion of een
gepauzeerde scèneboom:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Werk over frames spreiden

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

`defer()` werkt ook wanneer het werk alleen de huidige callback hoeft te verlaten.

<a id="flatten-a-task-returning-method"></a>

## Een methode die een Task retourneert afvlakken

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

Zonder `unwrap` is het resultaat de binnenste `Task`.

<a id="build-a-task-from-configuration"></a>

## Een taak opbouwen vanuit configuratie

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` accepteert gewone waarden, callables, signalen, objecten en samengestelde
arrays. Zie [INIT-normalisatie](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Een callback-API overbruggen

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

## Opnieuw proberen met backoff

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

Een productie-retry vereist meestal expliciete inspectie van het resultaat. Houd de retry-lus
in een normale coroutine en gebruik taken voor elke poging:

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

## Callback-nesting migreren

Voor:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

Na:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## Aangepaste gebeurtenisklasse

Wanneer een callback-bridge niet voldoende is, gebruik je `CustomTask` of `CustomCancel`. Zie
[Aangepaste taken en annuleringen](reference-custom.md) voor volledige voorbeelden.

<a id="distinguish-completion-from-cancellation"></a>

## Voltooiing onderscheiden van annulering

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Een vastgelopen aangepaste taak vermijden

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

Voor aangepaste taken erf je van `MonitoredCustomTask` en implementeer je
`is_indefinitely_pending()`; zie [Monitoring](concepts.md#monitoring-and-deadlocks).
