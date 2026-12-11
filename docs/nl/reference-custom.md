[Terug naar documentatie-index](index.md)

<a id="custom-tasks-and-cancels"></a>

# Aangepaste taken en annuleringen

De ingebouwde factories dekken de meeste gevallen. Wanneer een externe gebeurtenis of resource een eigen type nodig heeft, leid dan af van deze klassen.

| Basis | Gebruik deze wanneer |
| --- | --- |
| `CustomTask` | Je een aangepaste `Task`-implementatie nodig hebt. |
| `CustomCancel` | Je een aangepaste annuleringsbron nodig hebt. |
| `MonitoredCustomTask` | Een aangepaste taak in een deadlock kan belanden en moet worden gedetecteerd. |
| `MonitoredCustomCancel` | Een aangepaste annulering kan blijven hangen en moet worden gedetecteerd. |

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

`CustomTask` implementeert de `Task`-boekhouding. Je zorgt voor:

* een debugnaam die aan de constructor wordt doorgegeven;
* de gebeurtenis die `release_complete(result)` of `release_cancel()` aanroept;
* opschoning via `finalize()`.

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

### Regels

* Roep `release_complete` of `release_cancel` **precies één keer** aan.
* `finalize()` wordt precies één keer aangeroepen nadat de taak tot een einde is gekomen. Roep het niet zelf aan.
* Koppel signalen los en geef resources vrij in `finalize()`.
* Een `CustomTask` begint in behandeling. Hij wordt pas voltooid wanneer je hem vrijgeeft.
* Als je op een andere `CustomTask` wacht, gebruik je `temporary_wait` / `temporary_release`.
* Als je op een gewone `Task` wacht, geef je `get_cascade_cancel()` door als de annulering.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Geeft de naam terug die aan `super(name)` is doorgegeven. Implementeert `Task.get_name`.

**Gebruikssituaties:** logs, labels in de debugger, asserties in tests.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Geeft de status terug die door `CustomTask` wordt bijgehouden.

**Gebruikssituaties:** diagnostiek en logging die de exacte status nodig hebben.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Geeft een gedeelde annulering terug die wordt aangevraagd wanneer deze taak tot een einde komt, hetzij door voltooiing, hetzij door annulering.
Als de taak al is afgerond, is de geretourneerde annulering al aangevraagd.

**Gebruikssituaties**

* Geef hem door aan een onderliggende `Task.wait(cancel)`, zodat het kind stopt wanneer de ouder tot een einde komt.
* Voorkom verweesde wachtacties in combinatoren en aangepaste taken.
* Stop achtergrondwerk wanneer alleen het resultaat van de ouder nog nodig is.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Vraag de teruggegeven annulering niet handmatig aan.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Wacht totdat `release_complete` of `release_cancel` wordt aangeroepen. Een annuleringsverzoek annuleert deze taak via `release_cancel`.

**Gebruikssituaties:** aanroepers wachten op een aangepaste taak precies zoals op een ingebouwde taak.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Slaat het resultaat op, gaat over naar voltooid en wekt wachtenden.

**Gebruikssituaties**

* Voltooien wanneer een externe bewerking slaagt.
* De uiteindelijke waarde van een handmatige pijplijn publiceren.
* Een waarde teruggeven vanuit een aangepaste gebeurtenisbrug.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Gaat over naar geannuleerd en wekt wachtenden. `wait()` geeft `null` terug.

**Gebruikssituaties**

* Een externe bewerking laten mislukken.
* Afbreken wanneer een vereist object verdwijnt.
* Een aangepaste time-out of validatiefout implementeren.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Wacht op een andere `CustomTask` zonder de annulering van de aanroeper erop te registreren. Geef `self` door als `object`.

**Gebruikssituaties**

* Stel aangepaste taken samen zonder de wachtenden van de binnenste taak te verstoren.
* Vanuit meerdere aangepaste taken op een gedeelde taak wachten.
* Een specifieke wachtende vrijgeven met `temporary_release`.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Elke aanroep moet worden gepaard met `temporary_release`, normaal gesproken in `finalize()`.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Geeft de wachtactie vrij die door `temporary_wait(object)` is gemaakt. Een vrijgave die vóór `temporary_wait` plaatsvindt, wordt onthouden, zodat de wachtactie onmiddellijk terugkeert.

**Gebruikssituaties**

* Een afhankelijkheid annuleren zonder de binnenste taak te annuleren.
* Opruimen in `finalize()`.
* Een taak tot een einde laten komen terwijl de afhankelijke taken worden weggegooid.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Opschoningshook die precies één keer wordt aangeroepen wanneer de taak tot een einde komt.

**Gebruikssituaties**

* Signalen loskoppelen.
* Worker-nodes/timers vrijgeven.
* Verwijzingen naar `temporary_wait` vrijgeven.

Roep het niet rechtstreeks aan.

<a id="complete-example-signal-backed-custom-task"></a>

### Volledig voorbeeld: op signalen gebaseerde aangepaste taak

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

### Volledig voorbeeld: aangepaste taken samenstellen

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

`CustomCancel` implementeert de `Cancel`-boekhouding. Je zorgt voor:

* een debugnaam die aan de constructor wordt doorgegeven;
* de gebeurtenis die `request()` aanroept;
* opschoning via `finalize()`.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Regels

* Roep `request()` aan wanneer de gebeurtenis plaatsvindt. Latere aanroepen worden genegeerd.
* `requested` wordt één keer uitgezonden.
* `finalize()` wordt precies één keer na het verzoek aangeroepen. Roep het niet zelf aan.
* Koppel signalen los en geef resources vrij in `finalize()`.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Geeft terug of annulering is aangevraagd.

**Gebruikssituaties:** voorkomen dat na annulering nieuw werk wordt gestart, status controleren in tests, opschoning bewaken.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Geeft de naam terug die aan `super(name)` is doorgegeven.

**Gebruikssituaties:** logs, labels in de debugger, asserties in tests.

### CustomCancel.request

```gdscript
func request() -> void
```

Vraagt annulering aan, zendt `requested` uit en roept `finalize()` één keer aan.

**Gebruikssituaties**

* Een knop of invoeractie vraagt annulering aan.
* Een object met een levensduur wordt vrijgegeven.
* Een aangepast protocol ontvangt een afbreekbericht.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Opschoningshook die precies één keer na het verzoek wordt aangeroepen.

**Gebruikssituaties**

* Het bronsignaal loskoppelen.
* Een timer of worker vrijgeven.
* Verwijzingen wissen.

Roep het niet rechtstreeks aan.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Volledig voorbeeld: aangepaste annulering vanuit een methode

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

`MonitoredCustomTask` is een `CustomTask` die deadlocks rapporteert aan de monitor van de add-on. Gebruik hem wanneer een bug de taak voor altijd in behandeling kan laten blijven.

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

Wordt periodiek aangeroepen terwijl de taak in behandeling is. Geef alleen `true` terug wanneer geen toekomstige gebeurtenis de taak tot een einde kan brengen. De monitor roept `release_cancel()` aan nadat `is_indefinitely_pending()` `true` heeft teruggegeven bij `godot_task/monitor/confirm_frames` opeenvolgende controles (standaard `2`).

**Gebruikssituaties**

* Een vrijgegeven signaaleigenaar detecteren.
* Een verloren worker/verbinding detecteren.
* Een onmogelijke status in een toestandsmachine detecteren.

Gebruik het niet als normale time-outlogica; gebruik daarvoor `Cancel.timeout`.

## MonitoredCustomCancel

`MonitoredCustomCancel` is een `CustomCancel` die deadlocks rapporteert. Geef `true` terug vanuit `is_indefinitely_pending()` wanneer de annuleringsbron niet meer kan afgaan. De monitor roept `request()` aan na het geconfigureerde aantal opeenvolgende `true`-resultaten (`godot_task/monitor/confirm_frames`, standaard `2`).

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

## Checklist voor aangepaste implementaties

1. Roep `super(name)` aan in `_init`.
2. Voltooi of annuleer precies één keer.
3. Implementeer `finalize()`.
4. Koppel signalen los die je hebt verbonden.
5. Gebruik `get_cascade_cancel()` voor gewone `Task`-kinderen.
6. Gebruik `temporary_wait` / `temporary_release` voor `CustomTask`-kinderen.
7. Leid af van de gemonitorde variant als eeuwig wachten mogelijk is, en houd
   `is_indefinitely_pending()` `true` bij opeenvolgende controles.
8. Voeg tests toe voor de paden voor voltooien, annuleren en opschonen.
