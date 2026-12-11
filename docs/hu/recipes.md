[Vissza a dokumentáció indexéhez](index.md)

<a id="recipes"></a>

# Receptek

Konkrét minták gyakori helyzetekre. A szignatúrákért és a teljes viselkedésért lásd a [Task referenciát](reference-task.md) és a [Cancel referenciát](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Metódus vagy korutin becsomagolása

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Használd a `Task.from_method_name(self, &"load_level")` hívást, ha a metódus nem vár argumentumot.

<a id="wrap-a-one-shot-signal"></a>

## Egyszeri signal becsomagolása

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Az eredmény a signal argumentumainak tömbje. Ellenőrizd a task állapotát, ha meg kell különböztetned az időtúllépést egy befejezett signaltól.

<a id="wait-for-a-specific-signal-argument"></a>

## Várakozás egy adott signal-argumentumra

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Lemondás biztosítása egy metódus számára

A metódus elfogadhat egy további `Callable` argumentumot. Hívd meg a task lemondásához.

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

## Független munkák párhuzamos futtatása

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

Az `all` gyorsan meghiúsul: ha egy bemenet lemondódik, az összesített task is lemondódik. Használd az `all_settled`-et, ha minden elemet meg kell próbálni.

<a id="run-everything-and-inspect-each-outcome"></a>

## Mindent futtatása és az egyes eredmények vizsgálata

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

## A leggyorsabb sikeres eredmény használata

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

Az `any` figyelmen kívül hagyja a lemondott bemeneteket, amíg az összes le nem mondódik.

<a id="detect-the-first-settled-operation"></a>

## Az első lezárt művelet felismerése

Használd a `race`-t, ha a hiba is eredmény. A győztest `Task`-ként kapod vissza.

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

## Időtúllépés hozzáadása bármely várakozáshoz

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Ezt részesítsd előnyben a `Task.any(task, Task.delay(t))`-vel szemben, ha tudnod kell, hogy maga a task mondódott le.

<a id="cancel-a-whole-chain"></a>

## Teljes lánc lemondása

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

Amikor a cancel jelzést kap, az összesített task lemondódik, és a kaszkád leállítja a függőben lévő gyermekvárakozásokat.

<a id="sequence-ui-steps"></a>

## UI-lépések sorrendbe állítása

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Használd az `ignore_time_scale = true` beállítást, ha az UI-nak lassított mozgás vagy szüneteltetett fa közben is animálódnia kell:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Munka elosztása képkockák között

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

A `defer()` akkor is működik, ha a munkának csak az aktuális callbackből kell kilépnie.

<a id="flatten-a-task-returning-method"></a>

## Taskot visszaadó metódus kilapítása

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

`unwrap` nélkül az eredmény a belső `Task` lesz.

<a id="build-a-task-from-configuration"></a>

## Task létrehozása konfigurációból

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

A `Task.from` elfogad egyszerű értékeket, callable-öket, signalokat, objektumokat és összetett tömböket. Lásd az [INIT normalizálást](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Callback API áthidalása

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

## Újrapróbálkozás növekvő várakozással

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

Egy éles újrapróbálkozás általában explicit eredményvizsgálatot igényel. Tartsd az újrapróbálkozási ciklust egy normál korutinban, és minden kísérlethez használj taskot:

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

## Callbackek beágyazásának migrálása

Előtte:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

Utána:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## Egyéni eseményosztály

Ha a callback-áthidalás nem elég, használj `CustomTask`-et vagy `CustomCancel`-t. Teljes példákért lásd az [Egyéni taskok és cancelok](reference-custom.md) oldalt.

<a id="distinguish-completion-from-cancellation"></a>

## A befejezés és a lemondás megkülönböztetése

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Elakadt egyéni task elkerülése

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

Egyéni taskok esetén a `MonitoredCustomTask`-ből származtass, és implementáld az `is_indefinitely_pending()` metódust; lásd a [Monitorozás](concepts.md#monitoring-and-deadlocks) szakaszt.
