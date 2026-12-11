[Terug naar de documentatie-index](index.md)

<a id="task-reference"></a>

# Task-referentie

`Task` is een `Awaitable` die een in de toekomst bepaalde waarde vertegenwoordigt, met een coöperatieve annuleringsbron. Zie [Concepten](concepts.md) voor het toestandsmodel.

```gdscript
var result: Variant = await task.wait(cancel)
```

Nadat `wait()` terugkeert, is de taak altijd voltooid of geannuleerd. Een voltooide taak retourneert het resultaat; een geannuleerde taak retourneert `null`.

<a id="constants"></a>

## Constanten

| Constante | Doel |
| --- | --- |
| `Task.STATE_PENDING` | In afwachting, geen wachtenden. |
| `Task.STATE_PENDING_WITH_WAITERS` | In afwachting, minstens één wachtende. |
| `Task.STATE_COMPLETED` | Voltooid; resultaat beschikbaar. |
| `Task.STATE_CANCELED` | Geannuleerd; geen resultaat. |
| `Task.SKIP` | Jokerteken voor gefilterde signaalargumenten. |

<a id="method-index"></a>

## Methodenoverzicht

| Methode | Retourneert | Typisch gebruik |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Verpak een bekende waarde. |
| [canceled](#taskcanceled) | `Task` | Geef een fout of een onmiddellijke annulering weer. |
| [never](#tasknever) | `Task` | Houd een vertakking wachtend totdat een annulering binnenkomt. |
| [with_operators](#taskwith_operators) | `Array` | Overbrug callback-/handmatige voltooiing. |
| [from_method_name](#taskfrom_method_name) | `Task` | Wacht op een methode of coroutine op naam. |
| [from_method](#taskfrom_method) | `Task` | Wacht op een `Callable` of lambda. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Wacht op een genoemde methode met vaste argumenten. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Hetzelfde, met argumenten in een array. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Wacht op een callable met vaste argumenten. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Hetzelfde, met argumenten in een array. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Wacht op een genoemd signaal. |
| [from_signal](#taskfrom_signal) | `Task` | Wacht op een `Signal`-waarde. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Wacht op een overeenkomende signaalemissie. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Hetzelfde, met filter in een array. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Wacht op een overeenkomend `Signal`. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Hetzelfde, met filter in een array. |
| [from](#taskfrom) | `Task` | Normaliseer een dynamische INIT-waarde. |
| [from_v](#taskfrom_v) | `Task` | Hetzelfde, met de INIT in een array. |
| [then_method_name](#taskthen_method_name) | `Task` | Ga verder met een genoemde methode. |
| [then_method](#taskthen_method) | `Task` | Ga verder met een callable. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Ga verder met een gebonden genoemde methode. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Hetzelfde, met argumenten in een array. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Ga verder met een gebonden callable. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Hetzelfde, met argumenten in een array. |
| [then](#taskthen) | `Task` | Normaliseer een dynamische continuatie. |
| [then_v](#taskthen_v) | `Task` | Hetzelfde, met de continuatie in een array. |
| [all](#taskall) | `Task` | Wacht op alle resultaten. |
| [all_v](#taskall_v) | `Task` | Hetzelfde, met een array. |
| [all_settled](#taskall_settled) | `Task` | Wacht op alle uitkomsten. |
| [all_settled_v](#taskall_settled_v) | `Task` | Hetzelfde, met een array. |
| [any](#taskany) | `Task` | Wacht op het eerste voltooide resultaat. |
| [any_v](#taskany_v) | `Task` | Hetzelfde, met een array. |
| [race](#taskrace) | `Task` | Wacht op de eerste afgeronde taak. |
| [race_v](#taskrace_v) | `Task` | Hetzelfde, met een array. |
| [count](#taskcount) | `Task` | Tel voltooide invoer. |
| [count_v](#taskcount_v) | `Task` | Hetzelfde, met een array. |
| [index](#taskindex) | `Task` | Index van de eerste voltooide invoer. |
| [index_v](#taskindex_v) | `Task` | Hetzelfde, met een array. |
| [delay](#taskdelay) | `Task` | Slaap een aantal seconden. |
| [defer](#taskdefer) | `Task` | Hervat aan het einde van de uitgestelde wachtrij. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Hervat aan het begin van het volgende idle-frame. |
| [defer_idle](#taskdefer_idle) | `Task` | Hervat aan het einde van het volgende idle-frame. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Hervat aan het begin van het volgende physics-frame. |
| [defer_physics](#taskdefer_physics) | `Task` | Hervat aan het einde van het volgende physics-frame. |
| [unwrap](#taskunwrap) | `Task` | Maak geneste awaitable-resultaten plat. |
| [load](#taskload) | `Task` | Laad een resource op een werkthread. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | Wacht in één aanroep op `all_v`. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | Wacht in één aanroep op `all_settled_v`. |
| [wait_any_v](#taskwait_any_v) | `Variant` | Wacht in één aanroep op `any_v`. |
| [wait_race_v](#taskwait_race_v) | `Variant` | Wacht in één aanroep op `race_v`. |
| [wait_count_v](#taskwait_count_v) | `Variant` | Wacht in één aanroep op `count_v`. |
| [wait_index_v](#taskwait_index_v) | `Variant` | Wacht in één aanroep op `index_v`. |
| [wait_delay](#taskwait_delay) | `Variant` | Wacht in één aanroep op `delay`. |
| [wait_defer](#taskwait_defer) | `Variant` | Wacht in één aanroep op `defer`. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | Wacht in één aanroep op `defer_idle_frame`. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | Wacht in één aanroep op `defer_idle`. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | Wacht in één aanroep op `defer_physics_frame`. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | Wacht in één aanroep op `defer_physics`. |
| [wait](#taskwait) | `Variant` | Wacht op deze taak. |
| [is_pending](#taskis_pending) | `bool` | Test de wachtende toestand. |
| [is_completed](#taskis_completed) | `bool` | Test de voltooide toestand. |
| [is_canceled](#taskis_canceled) | `bool` | Test de geannuleerde toestand. |
| [get_state](#taskget_state) | `int` | Lees de exacte toestandsconstante. |
| [get_name](#taskget_name) | `StringName` | Lees de debugnaam. |

<a id="creation"></a>

## Aanmaken

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Maakt een al voltooide taak.

**Gebruikssituaties**

* Retourneer een synchrone waarde vanuit een functie die verder `Task` retourneert.
* Vul een `then`-keten.
* Bied een standaard- of fallbackwaarde.
* Schrijf tests die niet hoeven te wachten.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Maakt een al geannuleerde taak. `wait()` retourneert `null`.

**Gebruikssituaties**

* Geef een mislukte validatie of niet-beschikbare bewerking weer.
* Breek een keten vroegtijdig af.
* Test annuleringspaden.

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

Maakt een taak die nooit uit zichzelf voltooit.

**Gebruikssituaties**

* Houd een vertakking wachtend totdat een andere bron deze annuleert.
* Test time-out- en annuleringsgedrag.
* Houd een plaatsaanduiding vrij in een compositie.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Retourneert `[task, complete: Callable, cancel: Callable]`.

**Gebruikssituaties**

* Verpak een API die voltooiing via een callback meldt.
* Laat een editortool een taak handmatig voltooien.
* Bouw een aangepaste gebeurtenisbrug zonder een klasse.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Roep precies één van `complete` / `cancel` exact één keer aan.

<a id="methods-and-callables"></a>

## Methoden en callables

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Roep de genoemde methode aan en gebruik de retourwaarde als resultaat. Een methode met één extra `Callable`-argument ontvangt de annulerings-callable van de taak.

**Gebruikssituaties**

* Verpak een bestaande coroutine zoals `load_level()`.
* Volg de gangbare conventie van een `wait()`-methode (de standaardnaam).
* Zet een langdurige methode om naar een componeerbare waarde.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Roep een `Callable` rechtstreeks aan.

**Gebruikssituaties**

* Gebruik een inline lambda.
* Verpak een callable die in een variabele is opgeslagen.
* Vermijd een objectreferentie aan te houden wanneer de callable er al een bevat.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Roep een genoemde methode aan met vooraf geplaatste argumenten.

**Gebruikssituaties**

* Hergebruik een geparametriseerde methode.
* Partiële toepassing (`load("a")`, `load("b")`).
* Houd de aanroepsite kort in een compositie.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Niet-vararg-variant voor een argumentenarray. Gebruik deze wanneer argumenten dynamisch worden opgebouwd.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Roep een callable aan met vooraf geplaatste argumenten.

**Gebruikssituaties**

* Bind de ontvanger en argumenten aan een lambda.
* Maak van een algemene callable een bewerking zonder argumenten.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Niet-vararg-variant voor een argumentenarray.

<a id="signals"></a>

## Signalen

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Wacht op de volgende emissie van het genoemde signaal. Het resultaat is een `Array` met de signaalargumenten.

**Gebruikssituaties**

* Wacht op een eenmalige melding.
* Wacht op een voltooiingssignaal van UI/animatie/audio.
* Volg de conventie van een `completed`-signaal (de standaardnaam).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Wacht op een `Signal`-waarde.

**Gebruikssituaties**

* De aanroeper heeft al een signaalobject.
* Geef een signaal door via een generieke API.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Wacht op een signaalemissie waarvan de argumenten overeenkomen met het filter.

**Gebruikssituaties**

* Wacht op een specifieke entiteits-id.
* Wacht op een bepaalde toestandsovergang.
* Negeer ongerelateerde emissies.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Niet-vararg-variant voor een filterarray.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Gefilterde variant die een `Signal`-waarde accepteert.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Niet-vararg-variant voor een filterarray.

<a id="normalization"></a>

## Normalisatie

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Normaliseert een dynamische INIT-waarde naar een taak. Zie de [INIT-tabel](concepts.md#init-normalization).

**Gebruikssituaties**

* Bouw een generieke API die een waarde, callable, signaal of taak accepteert.
* Deserialiseer configuratie naar een taakbron.
* Ondersteun taakbeschrijvingen die door plugins worden geleverd.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

Niet-vararg-variant van `from`.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Continuaties

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Voert een genoemde methode uit nadat deze taak is voltooid.

**Gebruikssituaties**

* Sequentiële pipeline: laden → parseren → toepassen.
* Verwerk een resultaat na zonder awaits te nesten.
* Houd elke stap als een genoemde methode.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Als deze taak wordt geannuleerd, wordt de continuatie niet aangeroepen en wordt de geretourneerde taak geannuleerd.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Voert een callable uit nadat deze taak is voltooid.

**Gebruikssituaties**

* Inline-transformatie.
* Zet een resultaat om naar een andere vorm.
* Start een coroutine die het vorige resultaat nodig heeft.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Voert na voltooiing een genoemde methode uit met vooraf geplaatste argumenten.

**Gebruikssituaties**

* Hergebruik een geparametriseerde methode voor naverwerking.
* Geef configuratie door aan de volgende stap.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Niet-vararg-variant voor een argumentenarray.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Voert na voltooiing een callable uit met vooraf geplaatste argumenten.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Niet-vararg-variant voor een argumentenarray.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normaliseert een dynamische continuatie. Accepteert een waarde, taak, object met een `wait()`-methode, callable of samengestelde beschrijving.

**Gebruikssituaties**

* Bouw pipelines vanuit data.
* Ga verder met een gewone waarde wanneer er geen werk nodig is.
* Stuur door naar de juiste `then_*`-variant.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

Niet-vararg-variant van `then`.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Combinatoren

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Wacht tot alle invoer is voltooid. Resultaat: `Array` met resultaten in invoervolgorde. Annuleert wanneer een van de invoer annuleert. Lege invoer voltooit met `[]`.

**Gebruikssituaties**

* Voer onafhankelijk werk parallel uit.
* Laad meerdere resources voordat je een scène binnengaat.
* Verzamel resultaten van meerdere services.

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

Niet-vararg-variant van `all`.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Wacht tot alle invoer is afgerond, ongeacht of deze is voltooid of geannuleerd. Resultaat: `Array` met `Task`-objecten. Annuleert nooit vanwege een invoer.

**Gebruikssituaties**

* Voer alle opschoon- of validatiestappen uit, zelfs als sommige mislukken.
* Rapporteer succes/mislukking per item.
* Inspecteer fouten zonder de batch af te breken.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Niet-vararg-variant van `all_settled`.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Voltooit met het resultaat van de eerste **voltooide** invoer. Annuleert wanneer alle invoer annuleert. Lege invoer annuleert.

**Gebruikssituaties**

* Neem de snelste succesvolle respons.
* Probeer meerdere mirrors of caches.
* Wacht op een van meerdere alternatieve signalen.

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

Niet-vararg-variant van `any`.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Voltooit wanneer de eerste invoer **afrondt**, zelfs als die invoer is geannuleerd. Het resultaat is de afgeronde invoer als een `Task`. Lege invoer blijft voor altijd wachtend.

**Gebruikssituaties**

* Detecteer welke bewerking als eerste is voltooid, inclusief mislukking.
* Implementeer een first-to-finish-patroon waarbij mislukking ook informatie is.
* Combineer met `Cancel.timeout` wanneer een wachtende lege race moet worden begrensd.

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

Niet-vararg-variant van `race`.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Wacht tot alle invoer is afgerond en retourneert het aantal voltooide invoer.

**Gebruikssituaties**

* Rapporteer hoeveel van N bewerkingen zijn geslaagd.
* Beoordeel gedeeltelijk succes.
* Aggregeer batchresultaten zonder elke taak te bewaren.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

Niet-vararg-variant van `count`.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Voltooit met de op nul gebaseerde index van de eerste voltooide invoer. Annuleert als alle invoer annuleert. Lege invoer annuleert.

**Gebruikssituaties**

* Weet welke alternatieve optie is geslaagd.
* Selecteer een overeenkomende resource of endpoint op positie.
* Diagnoseer welk signaal als eerste is afgevuurd.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Niet-vararg-variant van `index`.

## Timing

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Wacht `timeout` seconden. Het resultaat is `timeout`. Negatieve time-outs annuleren; nul voltooit onmiddellijk met `0.0`.

**Gebruikssituaties**

* Tempo: cooldowns, animatievertragingen, backoff bij opnieuw proberen.
* Bied een fallback na een time-out met `Task.any`.
* Annuleer de taak waarop wordt gewacht zelf met `Cancel.timeout`.
* Vertraging voordat een pipeline wordt voortgezet.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Voltooit aan het einde van de huidige uitgestelde aanroepwachtrij. Resultaat: `null`.

**Gebruikssituaties**

* Laat het huidige signaal/de huidige callback eerst afronden voordat je verdergaat.
* Vermijd opnieuw binnengaan van een container terwijl deze wordt gewijzigd.
* Breek een lange synchrone lus op in beurten.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Voltooit aan het begin van het volgende idle-frame. Resultaat: procesdelta.

**Gebruikssituaties**

* Wacht op één gerenderd frame.
* Synchroniseer met visuals die door `_process` worden aangestuurd.
* Tijdmetingen in tests.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Voltooit aan het einde van het volgende idle-frame. Resultaat: procesdelta.

**Gebruikssituaties**

* Wacht tot alle idle-verwerking voor het frame is uitgevoerd.
* Stel werk uit totdat layout-/animatie-updates zijn afgerond.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Voltooit aan het begin van het volgende physics-frame. Resultaat: physics-delta.

**Gebruikssituaties**

* Synchroniseer met physics-verwerking.
* Meet de timing van physics-frames.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Voltooit aan het einde van het volgende physics-frame. Resultaat: physics-delta.

**Gebruikssituaties**

* Wacht op physics-afhandeling voordat je verdergaat.
* Stel wijzigingen uit tot na physics-callbacks.

<a id="results"></a>

## Resultaten

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Pakt geneste `Awaitable`-resultaten uit. `0` verpakt de huidige taak zonder uit te pakken; een negatieve diepte annuleert.

**Gebruikssituaties**

* Een methode retourneert een `Task` en de aanroeper wil de waarde ervan.
* Maak geneste composities plat.
* Normaliseer een heterogene API.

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

Laadt een resource op een werkthread. Voltooit met de resource of annuleert bij een fout.

**Gebruikssituaties**

* Laad scènes/resources zonder de hoofdthread te blokkeren.
* Laad meerdere resources parallel met `all`.
* Laad assets vooraf vóór een overgang.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

De HTTP-fabrieksfuncties delen hetzelfde resultaatformaat:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Een negatieve time-out annuleert; `0` betekent geen time-out. Foutstatuscodes zoals `404` voltooien nog steeds met een respons; alleen verzoekfouten en time-outs annuleren.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Gebruikssituaties:** JSON-/API-gegevens ophalen, een endpoint pollen, een bestand downloaden.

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

**Gebruikssituaties:** controleren of een resource bestaat, headers lezen zonder de body te downloaden.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Gebruikssituaties:** een formulier indienen, een resource aanmaken, JSON verzenden (`body` als string).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Gebruikssituaties:** een resource vervangen, een volledig document uploaden.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Gebruikssituaties:** een resource verwijderen, een body met het verwijderingsverzoek meesturen.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Gebruikssituaties:** toegestane methoden ontdekken (CORS-achtige preflight), API-mogelijkheden inspecteren.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Gebruikssituaties:** een resource gedeeltelijk bijwerken, een minimaal wijzigingsdocument verzenden.

<a id="wait-helpers"></a>

## Wachthulpfuncties

Deze maken een taak aan en wachten er in één aanroep op. Elk accepteert een optioneel laatste argument `cancel: Cancel`. Gebruik ze wanneer je de taak achteraf niet hoeft te inspecteren; maak de taak expliciet aan wanneer je `is_completed()` / `is_canceled()` nodig hebt.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wacht op `all_v`. Retourneert de resultatenarray of `null` als de bewerking is geannuleerd.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wacht op `all_settled_v`. Retourneert een array met taken of `null` als de bewerking is geannuleerd.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wacht op `any_v`. Retourneert het eerste voltooide resultaat of `null` als de bewerking is geannuleerd.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wacht op `race_v`. Retourneert de eerste afgeronde taak of `null` als de buitenste wachtaanroep wordt geannuleerd.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wacht op `count_v`. Retourneert het aantal voltooide taken of `null` als de bewerking is geannuleerd.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wacht op `index_v`. Retourneert de index van de eerste voltooide taak of `null` als de bewerking is geannuleerd.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Wacht op `delay`. Retourneert de vertragingswaarde of `null` als de bewerking is geannuleerd.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Wacht op `defer`. Retourneert `null`, ongeacht of de bewerking is voltooid of geannuleerd; gebruik `Task.defer()` rechtstreeks als je onderscheid moet maken.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Wacht op `defer_idle_frame`. Retourneert de procesdelta of `null` als de bewerking is geannuleerd.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Wacht op `defer_idle`. Retourneert de procesdelta of `null` als de bewerking is geannuleerd.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Wacht op `defer_physics_frame`. Retourneert de physics-delta of `null` als de bewerking is geannuleerd.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Wacht op `defer_physics`. Retourneert de physics-delta of `null` als de bewerking is geannuleerd.

<a id="inspection"></a>

## Inspectie

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Wacht tot de taak is afgerond. Retourneert het resultaat of `null` als de taak is geannuleerd.

**Gebruikssituaties**

* Lees het resultaat van een signaal of methode.
* Wacht op een compositie.
* Pas een time-out of externe annulering toe.

Moet met `await` worden gebruikt. Als de taak al is afgerond, retourneert deze onmiddellijk.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true` zolang de taak niet is voltooid en niet is geannuleerd.

**Gebruikssituaties**

* Vermijd dubbel werk starten.
* Bepaal of een taak nog een annuleringsbron nodig heeft.
* Controleer de begintoestand in tests.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true` wanneer een resultaat beschikbaar is.

**Gebruikssituaties**

* Onderscheid een voltooid `null`-resultaat van annulering.
* Controleer een taak na hervatting.
* Valideer een batchresultaat.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true` wanneer de taak is geannuleerd.

**Gebruikssituaties**

* Rapporteer time-out/mislukking.
* Vertak de opschoningslogica.
* Controleer annulering in tests.

### Task.get_state

```gdscript
func get_state() -> int
```

Retourneert een van de `Task.STATE_*`-constanten.

**Gebruikssituaties**

* Logging en diagnostiek.
* Beide wachtende toestanden onderscheiden.
* Protocolcode die de toestand serialiseert.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Retourneert een debugnaam zoals `&"Task.delay"`. De naam is niet uniek.

**Gebruikssituaties**

* Logberichten.
* Labels in de debugger.
* Testasserties.
