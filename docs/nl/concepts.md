[Terug naar documentatie-index](index.md)

# Concepts

Deze pagina legt het model achter de API uit. Zie voor details per methode
[Task-referentie](reference-task.md) en [Cancel-referentie](reference-cancel.md).

## Awaitable

`Awaitable` is de minimale interface:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` moet met `await` worden aangeroepen. Het retourneert:

* het resultaat wanneer de bewerking **is voltooid**;
* `null` wanneer de bewerking **is geannuleerd**.

`Task` is de belangrijkste implementatie. Implementeer `Awaitable` niet rechtstreeks; leid
in plaats daarvan af van [CustomTask](reference-custom.md).

<a id="task-lifecycle"></a>

## Task-levenscyclus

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

Een `Task` verkeert altijd in precies één status:

| Constante | Waarde | Betekenis | Terminaal |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Nog geen resultaat, geen aanroeper wacht. | Nee |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Nog geen resultaat, ten minste één aanroeper bevindt zich in `wait()`. | Nee |
| `Task.STATE_COMPLETED` | 2 | Het resultaat is beschikbaar. | Ja |
| `Task.STATE_CANCELED` | 3 | Er is geen resultaat. | Ja |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Zodra een taak is voltooid of geannuleerd, verandert deze nooit meer. Na
`await task.wait(...)` is de taak altijd ofwel voltooid ofwel geannuleerd.

<a id="reading-the-result"></a>

### Het resultaat lezen

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Een voltooide taak kan legitiem `null` retourneren. Wanneer `null` een geldig resultaat is,
controleer na het awaiten altijd `is_completed()` / `is_canceled()`. Hetzelfde geldt
voor `all_settled()`, dat een array van `Task`-objecten retourneert in plaats van onbewerkte
waarden.

<a id="inspection"></a>

### Inspectie

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Gebruik `is_pending()` in plaats van handmatig tegen beide pending-constanten te vergelijken.

<a id="cancellation"></a>

## Annulering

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

`Cancel` is een eenrichtingsverzoek:

```text
pending -> requested (terminal)
```

Het is coöperatief. Een taak houdt de cancel in de gaten die aan `wait()` is doorgegeven:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Wanneer de cancel om annulering verzoekt terwijl de taak pending is:

1. `wait()` retourneert `null`.
2. De taakstatus wordt `STATE_CANCELED`.
3. Alle resources die de taak bezit, worden gefinaliseerd.

Als de taak al is voltooid, wordt het resultaat niet weggegooid door een al aangevraagde
cancel door te geven; `wait()` retourneert onmiddellijk het opgeslagen resultaat.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### Annulering hoort bij de taak, niet alleen bij het wachten

Het annuleren van een wachtactie annuleert de taak. Dit is opzettelijk: een geannuleerde
`Task` is een afgewikkelde waarde die andere taken kunnen observeren. Het betekent ook dat
een taak niet opnieuw mag worden gebruikt nadat de wachtactie ervan is geannuleerd.

<a id="combining-cancellation-sources"></a>

### Annuleringsbronnen combineren

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

Een lege `Cancel.merged()` is al aangevraagd. `Cancel.merged(a, b)` wordt aangevraagd
zodra een van de invoeren is aangevraagd.

<a id="propagating-cancellation-through-a-chain"></a>

### Annulering door een keten propageren

Wanneer een taak op een andere taak wacht en de onderliggende taak moet stoppen wanneer
de bovenliggende taak wordt afgewikkeld, gebruik `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

De geretourneerde cancel wordt aangevraagd wanneer de bovenliggende taak wordt voltooid
of geannuleerd. Dit voorkomt verweesde wachtacties van onderliggende taken wanneer slechts
één tak van een compositie nodig is.

Voor een aangepaste taak die op een andere `CustomTask` wacht, gebruik
`temporary_wait(self)` / `temporary_release(self)` in plaats van `wait()`. Zie
[Aangepaste taken en cancels](reference-custom.md).

<a id="task-sources"></a>

## Task-bronnen

<a id="completed-canceled-and-never"></a>

### Voltooid, geannuleerd en nooit

| Fabrieksmethode | Status | Resultaat |
| --- | --- | --- |
| `Task.completed(value)` | Voltooid | `value` |
| `Task.canceled()` | Geannuleerd | `null` |
| `Task.never()` | Pending | Voltooit nooit zonder een `Cancel` |
| `Task.with_operators()` | Pending | Afgewikkeld door de geretourneerde callables |

`Task.with_operators()` retourneert `[task, complete, cancel]`. Roep precies één van
`complete` of `cancel` aan, en dat één keer.

<a id="methods-and-coroutines"></a>

### Methoden en coroutines

`Task.from_method` / `from_method_name` roepen de methode aan en gebruiken de retourwaarde
als resultaat. Een methode mag een coroutine zijn (gebruik `await` erin).

Als de methode één extra `Callable` als laatste argument accepteert, geeft de taak
zijn annulerings-callable door:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Gebonden varianten plaatsen de meegegeven argumenten vooraan:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Signalen

Een op een signaal gebaseerde taak voltooit bij de volgende emissie. Het resultaat is een
`Array` van de signaalargumenten:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Gefilterde varianten wachten op een overeenkomende emissie:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* De filtergrootte moet overeenkomen met het aantal signaalargumenten.
* `Task.SKIP` / `Cancel.SKIP` komt overeen met elke waarde voor dat argument.
* Zonder filters wint de eerste emissie.

<a id="delay-and-frame-boundaries"></a>

### Vertraging en framegrenzen

| Fabrieksmethode | Voltooit bij | Resultaat |
| --- | --- | --- |
| `Task.delay(t)` | Na `t` seconden | `t` |
| `Task.defer()` | Einde van de huidige uitgestelde wachtrij | `null` |
| `Task.defer_idle_frame()` | Begin van het volgende idle-frame | process-delta |
| `Task.defer_idle()` | Einde van het volgende idle-frame | process-delta |
| `Task.defer_physics_frame()` | Begin van het volgende physics-frame | physics-delta |
| `Task.defer_physics()` | Einde van het volgende physics-frame | physics-delta |

`Task.delay` met een negatieve time-out retourneert een geannuleerde taak; nul voltooit
onmiddellijk met `0.0`. `ignore_pause` en `ignore_time_scale` worden doorgegeven aan
de onderliggende `SceneTreeTimer`.

<a id="resource-loads-and-http"></a>

### Resources laden en HTTP

`Task.load` gebruikt een werkthread en voltooit met de geladen resource.
`Task.http_*` gebruikt `HTTPRequest` en voltooit met een resultaatwoordenboek:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Beide annuleren bij een fout. HTTP-foutstatuscodes zoals `404` voltooien nog steeds
met een responsbody; alleen verzoekfouten en time-outs annuleren de taak.

<a id="composition-semantics"></a>

## Semantiek van compositie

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

Voltooit wanneer **alle** invoeren voltooien. Het resultaat is een `Array` in de volgorde van de invoer.
Annuleert wanneer een van de invoeren annuleert. Lege invoer voltooit met `[]`.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Voltooit wanneer **alle** invoeren zijn afgewikkeld, ongeacht of ze zijn voltooid of geannuleerd. Het
resultaat is een `Array` van `Task`-objecten. Lege invoer voltooit met `[]`.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Voltooit met het resultaat van de invoer die **als eerste is voltooid**. Annuleert wanneer alle
invoeren annuleren. Lege invoer annuleert onmiddellijk.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Voltooit wanneer **een van de** invoeren is afgewikkeld, inclusief een geannuleerde invoer. Het resultaat is
de afgewikkelde invoer als een `Task`, niet de onbewerkte waarde ervan. Lege invoer blijft voor altijd
pending.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Verschil met `any`: `any` wacht op een **voltooide** waarde en negeert
geannuleerde invoeren totdat alle invoeren annuleren; `race` accepteert de eerste **afgewikkelde** invoer,
zelfs een geannuleerde.

<a id="count-and-index"></a>

### count en index

`count` voltooit met het aantal voltooide invoeren nadat alle invoeren zijn afgewikkeld.
`index` voltooit met de op nul gebaseerde index van de eerste voltooide invoer en
annuleert als alle invoeren annuleren.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Samenvatting van lege invoer

| Fabrieksmethode | Gedrag bij lege invoer |
| --- | --- |
| `all` | voltooit met `[]` |
| `all_settled` | voltooit met `[]` |
| `any` | geannuleerd |
| `race` | voor altijd pending |
| `count` | voltooit met `0` |
| `index` | geannuleerd |
| `Cancel.merged` | onmiddellijk aangevraagd |

<a id="init-normalization"></a>

## INIT-normalisatie

`Task.from(...)` normaliseert zijn argumenten met deze prioriteit. Lagere rijen hebben
een lagere prioriteit.

| INIT | Verwerking |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name` als de methode bestaat, anders `from_filtered_signal_name` als het signaal bestaat |
| `Object, String` | `from_method_name` als de methode bestaat, anders `from_signal_name` als het signaal bestaat |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | wikkelt de taak in; een al geannuleerde taak wordt geannuleerd |
| `Object` | `from_method_name(object, &"wait")` als het `wait()` heeft, anders `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Gewone waarde | `completed(value)` |

`Task.then(...)` gebruikt hetzelfde idee, maar verwijst naar de overeenkomstige
`then_*`-methoden.

`Cancel.from(...)` heeft zijn eigen normalisatie:

| INIT | Verwerking |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | wikkelt het in; een al aangevraagde cancel wordt aangevraagd |
| `Object` | `from_signal_name(object, &"completed")` |
| Leeg | `canceled()` |
| Al het andere | aangevraagde cancel (en een foutmelding) |

<a id="monitoring-and-deadlocks"></a>

## Monitoring en deadlocks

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

Aangepaste taken en cancels die voor altijd kunnen wachten, moeten afleiden van
`MonitoredCustomTask` / `MonitoredCustomCancel` en
`is_indefinitely_pending()` implementeren.

De add-on controleert één keer per frame gemonitorde objecten die pending zijn. Een deadlock wordt pas
bevestigd nadat `is_indefinitely_pending()` `true` retourneert bij
`godot_task/monitor/confirm_frames` opeenvolgende controles (standaard `2`). Wanneer
bevestigd:

* een gemonitorde taak wordt geannuleerd via `release_cancel()`;
* een gemonitorde cancel wordt aangevraagd via `request()`.

Na een detectie kan de monitor tot
`godot_task/monitor/max_recursion` vervolgcontroles in hetzelfde frame uitvoeren om taken af te wikkelen
die afhankelijk zijn van de taak met de deadlock.

Monitoring wordt beheerd door de projectinstellingen `godot_task/monitor/*`. Het is een
vangnet voor bugs, geen normaal mechanisme voor controlestroom.

<a id="errors-and-debug-settings"></a>

## Fouten en foutopsporingsinstellingen

Fabrieksmethoden valideren hun invoer. Bij een fout drukken ze een add-on-bericht af
(tenzij `godot_task/debug/suppress_error_message` is ingeschakeld) en retourneren ze een
geannuleerde taak/cancel in plaats van een uitzondering te gooien.

Strikte validatie van methoden en signalen kan signatures vroegtijdig afwijzen:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Interne klassen

Klassen en bestanden waarvan de naam met een underscore begint (bijvoorbeeld
`_Autoload.gd`, `_Completed.gd`, `_From*.gd`) zijn implementatiedetails.
Gebruik in plaats daarvan de openbare fabrieksmethoden en extensiebasisklassen.
