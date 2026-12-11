[Terug naar documentatie-index](index.md)

<a id="cancel-reference"></a>

# Cancel-referentie

`Cancel` is een eenzijdig annuleringsverzoek. Het begint als wachtend, wordt eenmalig aangevraagd en keert nooit terug naar wachtend.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

Zie [Concepten](concepts.md#cancellation) voor de semantiek van annulering.

<a id="members"></a>

## Leden

### Cancel.SKIP

Jokertekenwaarde voor gefilterde signaalargumenten.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Wordt precies één keer uitgezonden wanneer annulering wordt aangevraagd. Gebruik bij voorkeur `is_requested()` wanneer het verzoek al kan hebben plaatsgevonden.

**Gebruiksscenario's**

* Voer onmiddellijk opschoning uit wanneer een annuleringsbron afgaat.
* Werk de UI bij (een knop in- of uitschakelen).
* Koppel een `Cancel` aan een ander systeem.

<a id="method-index"></a>

## Methodenindex

| Methode | Retourneert | Typisch gebruiksscenario |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Een bron die al is aangevraagd. |
| [with_operators](#cancelwith_operators) | `Array` | Handmatige/externe annulering. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Annuleer wanneer een benoemd signaal afgaat. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Annuleer wanneer een `Signal` afgaat. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Annuleer bij een overeenkomende uitzending. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Hetzelfde, met filter in een array. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Gefilterde variant voor een `Signal`. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Hetzelfde, met filter in een array. |
| [from](#cancelfrom) | `Cancel` | Normaliseer een dynamische INIT-waarde. |
| [from_v](#cancelfrom_v) | `Cancel` | Hetzelfde, met de INIT-array. |
| [timeout](#canceltimeout) | `Cancel` | Deadline. |
| [deferred](#canceldeferred) | `Cancel` | Annuleer aan het einde van het huidige frame. |
| [merged](#cancelmerged) | `Cancel` | Combineer annuleringsbronnen. |
| [merged_v](#cancelmerged_v) | `Cancel` | Hetzelfde, met een array. |
| [is_requested](#cancelis_requested) | `bool` | Lees de annuleringsstatus. |
| [get_name](#cancelget_name) | `StringName` | Debugnaam. |

<a id="creation"></a>

## Aanmaken

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Maakt een reeds aangevraagde annulering.

**Gebruiksscenario's**

* Geef een onmiddellijke afbreking weer.
* Kortsluit een methode die een `Cancel` retourneert.
* Test annuleringspaden.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Retourneert `[cancel, request: Callable]`.

**Gebruiksscenario's**

* Koppel een niet-signaalevenement (een methodeaanroep, een UI-actie).
* Laat een editortool handmatig annulering aanvragen.
* Bouw een aangepaste annulering zonder een klasse.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Roep `request` één keer aan. Latere aanroepen worden genegeerd.

<a id="signal-sources"></a>

## Signaalbronnen

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Vraagt annulering aan wanneer het benoemde signaal afgaat.

**Gebruiksscenario's**

* Annuleer een taak wanneer een node de scèneboom verlaat of een dialoogvenster sluit.
* Gebruik een bestaand `completed`-signaal (de standaardnaam).
* Koppel een langdurige wachttijd aan een levensduursignaal.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Vraagt annulering aan wanneer het `Signal` afgaat.

**Gebruiksscenario's**

* De aanroeper heeft al een signaalobject.
* Geef een signaal door via een generieke API.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Vraagt annulering aan bij een overeenkomende signaaluitzending.

**Gebruiksscenario's**

* Annuleer alleen wanneer een specifiek item wordt verwijderd.
* Negeer niet-gerelateerde statuswijzigingen.
* Filter op id en gebruik `Cancel.SKIP` voor de rest.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Niet-vararg-variant voor een filterarray.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Gefilterde variant die een `Signal`-waarde aanneemt.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Niet-vararg-variant voor een filterarray.

<a id="normalization"></a>

## Normalisatie

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Normaliseert een dynamische INIT-waarde naar een annulering. Zie de
[Cancel-INIT-tabel](concepts.md#init-normalization).

**Gebruiksscenario's**

* Bouw een generieke annulerings-API.
* Accepteer een signaal, een object, een annulering of een taakbeschrijving.
* Ondersteun door plug-ins geleverde annuleringsbronnen.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Niet-vararg-variant. Geef de argumentarray door die `from` zou hebben ontvangen:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Timing en samenstelling

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Vraagt na `timeout_` seconden annulering aan. Een waarde van `0` of minder vraagt onmiddellijk annulering aan.

**Gebruiksscenario's**

* Begrens een netwerkverzoek of een lange wachttijd.
* Implementeer een deadline voor opnieuw proberen.
* Bescherm tegen een vastgelopen aangepaste taak.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Vraagt aan het einde van het huidige frame annulering aan.

**Gebruiksscenario's**

* Annuleer nadat de huidige callback is voltooid.
* Vermijd annuleren terwijl een container wordt gewijzigd.
* Test het gedrag "annuleer na één beurt".

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Vraagt annulering aan zodra een van de invoeren dat doet. Een lege `merged()` is al aangevraagd.

**Gebruiksscenario's**

* Combineer een timeout, een UI-annuleringsknop en een levensduursignaal.
* Laat meerdere systemen dezelfde taak stoppen.
* Centraliseer annuleringsbronnen voor een scherm.

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"),
	Cancel.from_signal_name(self, &"tree_exiting"))
```

### Cancel.merged_v

```gdscript
static func merged_v(init_array: Array) -> Cancel
```

Niet-vararg-variant voor een array van INIT-waarden.

<a id="inspection"></a>

## Inspectie

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true` zodra annulering is aangevraagd. Wordt nooit weer `false`.

**Gebruiksscenario's**

* Controleer of opschoning al is uitgevoerd.
* Vermijd het inplannen van meer werk na annulering.
* Doe asserties op de status in tests.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Retourneert een debugnaam zoals `&"Cancel.timeout"`. De naam is niet uniek.

**Gebruiksscenario's**

* Logboekregistratie.
* Debuggerlabels.
* Testasserties.
