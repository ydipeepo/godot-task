[Terug naar README](../../README.nl.md)

<a id="godot-task-documentation"></a>

# Godot Task-documentatie

Godot Task is een GDScript-add-on die één enkele awaitbare abstractie biedt voor
signalen, coroutines, timers, het laden van resources en HTTP-verzoeken. Het is
ontworpen voor pseudo-asynchrone code waarin callbacks anders genest zouden worden.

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

## Documentatieoverzicht

| Document | Lees het wanneer je iets moet doen... |
| --- | --- |
| [Concepten](concepts.md) | Begrijp toestanden, annulering, INIT-waarden en monitoring |
| [Task-referentie](reference-task.md) | Zoek een `Task`-methode, het bijbehorende resultaat en gebruiksscenario's op |
| [Cancel-referentie](reference-cancel.md) | Zoek een `Cancel`-bron of annuleringsidioom op |
| [Aangepaste taken en cancels](reference-custom.md) | Implementeer je eigen `Task` of `Cancel` |
| [Recepten](recipes.md) | Kopieer een patroon voor een concrete situatie |

<a id="requirements-and-installation"></a>

## Vereisten en installatie

* Godot **4.8** of nieuwer.
* Kopieer `addons/godot-task` naar je project.
* Schakel **Godot Task** in via **Project > Project Settings > Plugins**.
* De plug-in voegt automatisch de singleton `_TaskAutoload` toe.

<a id="what-the-add-on-gives-you"></a>

## Wat de add-on je biedt

* `Task`: een waarde die in de toekomst wordt bepaald, met de toestanden
  **in afwachting**, **voltooid** en **geannuleerd**.
* `Cancel`: een eenrichtingsannuleringsverzoek dat kan worden samengesteld, van
  een time-out kan worden voorzien en op signaalargumenten kan worden gefilterd.
* `CustomTask` / `CustomCancel`: uitbreidingspunten voor externe gebeurtenissen.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: taak- en
  cancel-basisklassen voor aangepaste implementaties die deadlocks melden.
* Combinatoren: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Standaardbronnen: methoden, gebonden methoden, signalen, gefilterde signalen,
  vertragingen, framegrenzen, het laden van resources en HTTP-verzoeken.

<a id="five-minute-tour"></a>

## Rondleiding van vijf minuten

<a id="await-a-value"></a>

### Wacht op een waarde

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Wacht op een signaal

Het resultaat is een `Array` die de signaalargumenten bevat.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Wacht op een methode of coroutine

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Wachten annuleren

Door een `Cancel` door te geven, annuleer je het wachten **en** de taak zelf.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Stel taken samen

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Projectinstellingen

De plug-in definieert deze instellingen onder **Project > Project Settings**:

| Instelling | Standaard | Doel |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Deadlockmonitoring inschakelen. |
| `godot_task/monitor/max_recursion` | `3` | Maximaal aantal vervolgpatrouilles nadat een deadlock is gedetecteerd. `0` schakelt vervolgpatrouilles uit. |
| `godot_task/monitor/confirm_frames` | `2` | Aantal opeenvolgende `true`-resultaten dat vereist is voordat een taak/cancel als afgerond wordt beschouwd. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Annuleer resterende gemonitorde objecten bij afsluiten. |
| `godot_task/debug/suppress_error_message` | `false` | Foutmeldingen van de add-on onderdrukken. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Methodehandtekeningen valideren wanneer een taak wordt aangemaakt. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Signaalfilters valideren wanneer een cancel/taak wordt aangemaakt. |

<a id="license"></a>

## Licentie

MIT. Zie [LICENSE](../../LICENSE).
