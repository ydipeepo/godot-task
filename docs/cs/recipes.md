[Zpět na index dokumentace](index.md)

<a id="recipes"></a>

# Recepty

Konkrétní vzory pro běžné situace. Signatury a úplné chování najdete
v [referenční příručce Task](reference-task.md) a [referenční příručce Cancel](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Obalení metody nebo korutiny

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Použijte `Task.from_method_name(self, &"load_level")`, pokud metoda nepřijímá
žádné argumenty.

<a id="wrap-a-one-shot-signal"></a>

## Obalení jednorázového signálu

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Výsledkem je pole argumentů signálu. Pokud potřebujete rozlišit časový limit od
dokončeného signálu, zkontrolujte stav úlohy.

<a id="wait-for-a-specific-signal-argument"></a>

## Čekání na konkrétní argument signálu

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Poskytnutí možnosti zrušení metodě

Metoda může přijímat jeden další argument typu `Callable`. Zavoláním tohoto
argumentu zrušíte úlohu.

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

## Spuštění nezávislé práce paralelně

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` selhává rychle: pokud se jeden vstup zruší, zruší se i agregovaná úloha.
Použijte `all_settled`, když se musí každá položka zkusit.

<a id="run-everything-and-inspect-each-outcome"></a>

## Spuštění všeho a kontrola každého výsledku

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

## Použití nejrychlejšího úspěšného výsledku

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` ignoruje zrušené vstupy, dokud se nezruší všechny.

<a id="detect-the-first-settled-operation"></a>

## Detekce první dokončené operace

Použijte `race`, když je výsledkem i selhání. Vítěz je vrácen jako `Task`.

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

## Přidání časového limitu k libovolnému čekání

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Upřednostněte tento postup před `Task.any(task, Task.delay(t))`, pokud
potřebujete vědět, že byla zrušena samotná úloha.

<a id="cancel-a-whole-chain"></a>

## Zrušení celého řetězce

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

Když požadavek na zrušení přijde, agregovaná úloha se zruší a kaskáda zastaví
čekající podřízené úlohy.

<a id="sequence-ui-steps"></a>

## Posloupnost kroků UI

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Použijte `ignore_time_scale = true`, když má UI animovat během zpomaleného pohybu
nebo pozastaveného stromu:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Rozložení práce mezi snímky

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

`defer()` také funguje, když práce potřebuje pouze opustit aktuální zpětné volání.

<a id="flatten-a-task-returning-method"></a>

## Zploštění metody vracející úlohu

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

Bez `unwrap` je výsledkem vnitřní `Task`.

<a id="build-a-task-from-configuration"></a>

## Sestavení úlohy z konfigurace

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` přijímá prosté hodnoty, callable, signály, objekty a složená pole.
Viz [normalizace INIT](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Přemostění callback API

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

## Opakování s odstupňovaným zpožděním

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

Produkční opakování obvykle vyžaduje explicitní kontrolu výsledku. Ponechte
smyčku opakování v běžné korutině a pro každý pokus použijte úlohu:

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

## Migrace vnořených callbacků

Před:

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

## Vlastní třída událostí

Když přemostění callbacku nestačí, použijte `CustomTask` nebo `CustomCancel`.
Úplné příklady najdete v části [Vlastní úlohy a zrušení](reference-custom.md).

<a id="distinguish-completion-from-cancellation"></a>

## Rozlišení dokončení od zrušení

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Vyhnutí se zaseknuté vlastní úloze

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

U vlastních úloh dědte z `MonitoredCustomTask` a implementujte
`is_indefinitely_pending()`; viz [Monitorování](concepts.md#monitoring-and-deadlocks).
