[Back to documentation index](index.md) -> [Takaisin dokumentaation hakemistoon](index.md)

<a id="recipes"></a>

# Reseptit

Konkreettisia malleja yleisiin tilanteisiin. Katso allekirjoitukset ja täysi toiminta [Task-viitteestä](reference-task.md) ja [Cancel-viitteestä](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Kääri metodi tai korutiini

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Käytä `Task.from_method_name(self, &"load_level")` -kutsua, kun metodi ei ota argumentteja.

<a id="wrap-a-one-shot-signal"></a>

## Kääri kertaluonteinen signaali

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Tulos on signaalin argumenteista koostuva taulukko. Tarkista tehtävän tila, jos sinun on erotettava aikakatkaisu valmistuneesta signaalista.

<a id="wait-for-a-specific-signal-argument"></a>

## Odota tiettyä signaalin argumenttia

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Tarjoa peruutus metodille

Metodi voi hyväksyä yhden ylimääräisen `Callable`-argumentin. Kutsu sitä tehtävän peruuttamiseksi.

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

## Suorita riippumaton työ rinnakkain

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` epäonnistuu nopeasti: jos yksi syöte peruutetaan, kooste peruutetaan. Käytä `all_settled`-toimintoa, kun jokainen kohde on yritettävä.

<a id="run-everything-and-inspect-each-outcome"></a>

## Suorita kaikki ja tarkastele jokaista lopputulosta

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

## Käytä nopeinta onnistunutta tulosta

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` jättää peruutetut syötteet huomiotta, kunnes ne kaikki peruutetaan.

<a id="detect-the-first-settled-operation"></a>

## Tunnista ensimmäinen ratkennut operaatio

Käytä `race`-toimintoa, kun myös epäonnistuminen on tulos. Voittaja palautetaan `Task`-oliona.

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

## Lisää aikakatkaisu mihin tahansa odotukseen

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Suosi tätä `Task.any(task, Task.delay(t))` -kutsun sijaan, kun sinun on tiedettävä, että itse tehtävä peruutettiin.

<a id="cancel-a-whole-chain"></a>

## Peruuta koko ketju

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

Kun peruutus aktivoituu, koostetehtävä peruutetaan ja kaskadi pysäyttää alitehtävien odotukset.

<a id="sequence-ui-steps"></a>

## Järjestä käyttöliittymän vaiheet

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Käytä `ignore_time_scale = true` -asetusta, kun käyttöliittymän on animoiduttava hidastuksessa tai pysäytetyssä puussa:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Jaa työ usealle ruudulle

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

`defer()` toimii myös, kun työn tarvitsee vain poistua nykyisestä takaisinkutsusta.

<a id="flatten-a-task-returning-method"></a>

## Litistä tehtävän palauttava metodi

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

Ilman `unwrap`-kutsua tulos on sisempi `Task`.

<a id="build-a-task-from-configuration"></a>

## Rakenna tehtävä konfiguraatiosta

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` hyväksyy tavalliset arvot, kutsuttavat, signaalit, oliot ja yhdistelmätaulukot. Katso [INIT-normalisointi](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Sovita takaisinkutsu-API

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

## Yritä uudelleen kasvavalla viiveellä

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

Tuotantokäytössä uudelleenyritys vaatii yleensä tuloksen eksplisiittistä tarkastelua. Pidä uudelleenyrityssilmukka tavallisessa korutiinissa ja käytä tehtäviä jokaiseen yritykseen:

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

## Siirrä takaisinkutsujen sisäkkäisyys

Ennen:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

Jälkeen:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## Mukautettu tapahtumaluokka

Kun takaisinkutsusilta ei riitä, käytä `CustomTask`- tai `CustomCancel`-luokkaa. Katso täydelliset esimerkit [Mukautetut tehtävät ja peruutukset](reference-custom.md) -sivulta.

<a id="distinguish-completion-from-cancellation"></a>

## Erota valmistuminen peruutuksesta

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Vältä jumiin jäävä mukautettu tehtävä

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

Mukautettujen tehtävien kohdalla peri `MonitoredCustomTask` ja toteuta `is_indefinitely_pending()`; katso [Valvonta](concepts.md#monitoring-and-deadlocks).
