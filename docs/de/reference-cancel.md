[Zurück zum Dokumentationsindex](index.md)

<a id="cancel-reference"></a>

# Cancel-Referenz

`Cancel` ist eine einmalige Abbruchanforderung. Sie beginnt im Status „ausstehend“, wird einmalig angefordert und kehrt nie in den Status „ausstehend“ zurück.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

Siehe [Konzepte](concepts.md#cancellation) für die Abbruchsemantik.

<a id="members"></a>

## Mitglieder

### Cancel.SKIP

Wildcard-Wert für gefilterte Signalargumente.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Wird genau einmal ausgesendet, wenn ein Abbruch angefordert wird. Bevorzuge `is_requested()`, wenn die Anforderung bereits erfolgt sein könnte.

**Anwendungsfälle**

* Bereinigung sofort ausführen, wenn eine Abbruchquelle auslöst.
* UI aktualisieren (einen Button aktivieren/deaktivieren).
* Ein `Cancel` an ein anderes System anbinden.

<a id="method-index"></a>

## Methodenindex

| Methode | Rückgabe | Typischer Anwendungsfall |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Eine Quelle, die bereits angefordert ist. |
| [with_operators](#cancelwith_operators) | `Array` | Manueller/externer Abbruch. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Abbrechen, wenn ein benanntes Signal ausgelöst wird. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Abbrechen, wenn ein `Signal` ausgelöst wird. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Abbrechen bei einer passenden Aussendung. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Dasselbe, mit Filter in einem Array. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Gefilterte Variante für ein `Signal`. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Dasselbe, mit Filter in einem Array. |
| [from](#cancelfrom) | `Cancel` | Einen dynamischen INIT-Wert normalisieren. |
| [from_v](#cancelfrom_v) | `Cancel` | Dasselbe, mit dem INIT-Array. |
| [timeout](#canceltimeout) | `Cancel` | Zeitlimit. |
| [deferred](#canceldeferred) | `Cancel` | Am Ende des aktuellen Frames abbrechen. |
| [merged](#cancelmerged) | `Cancel` | Abbruchquellen kombinieren. |
| [merged_v](#cancelmerged_v) | `Cancel` | Dasselbe, mit einem Array. |
| [is_requested](#cancelis_requested) | `bool` | Den Abbruchstatus lesen. |
| [get_name](#cancelget_name) | `StringName` | Debug-Name. |

<a id="creation"></a>

## Erstellung

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Erstellt einen bereits angeforderten Cancel.

**Anwendungsfälle**

* Einen sofortigen Abbruch darstellen.
* Eine Methode, die einen `Cancel` zurückgibt, vorzeitig beenden.
* Abbruchpfade testen.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Gibt `[cancel, request: Callable]` zurück.

**Anwendungsfälle**

* Ein Nicht-Signal-Ereignis anbinden (einen Methodenaufruf, eine UI-Aktion).
* Ein Editor-Tool den Abbruch manuell anfordern lassen.
* Einen benutzerdefinierten Cancel ohne Klasse erstellen.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Rufe `request` einmal auf. Spätere Aufrufe werden ignoriert.

<a id="signal-sources"></a>

## Signalquellen

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Fordert einen Abbruch an, wenn das benannte Signal ausgelöst wird.

**Anwendungsfälle**

* Eine Aufgabe abbrechen, wenn ein Node den Tree verlässt oder ein Dialog geschlossen wird.
* Ein vorhandenes `completed`-Signal verwenden (der Standardname).
* Ein lang andauerndes Warten an ein Lebenszyklus-Signal koppeln.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Fordert einen Abbruch an, wenn das `Signal` ausgelöst wird.

**Anwendungsfälle**

* Der Aufrufer besitzt bereits ein Signalobjekt.
* Ein Signal durch eine generische API weiterleiten.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Fordert einen Abbruch bei einer passenden Signalaussendung an.

**Anwendungsfälle**

* Nur abbrechen, wenn ein bestimmtes Element entfernt wird.
* Nicht zugehörige Zustandsänderungen ignorieren.
* Nach ID filtern und `Cancel.SKIP` für den Rest verwenden.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Nicht-Vararg-Variante für ein Filterarray.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Gefilterte Variante, die einen `Signal`-Wert entgegennimmt.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Nicht-Vararg-Variante für ein Filterarray.

<a id="normalization"></a>

## Normalisierung

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Normalisiert einen dynamischen INIT-Wert zu einem Cancel. Siehe die [Cancel-INIT-Tabelle](concepts.md#init-normalization).

**Anwendungsfälle**

* Eine generische Abbruch-API erstellen.
* Ein Signal, ein Objekt, einen Cancel oder eine Taskbeschreibung akzeptieren.
* Von Plugins bereitgestellte Abbruchquellen unterstützen.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Nicht-Vararg-Variante. Übergib das Argumentarray, das `from` erhalten hätte:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Zeitsteuerung und Komposition

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Fordert einen Abbruch nach `timeout_` Sekunden an. Ein Wert von `0` oder weniger fordert sofort an.

**Anwendungsfälle**

* Eine Netzwerkanfrage oder ein langes Warten begrenzen.
* Eine Wiederholungsfrist implementieren.
* Gegen eine hängende benutzerdefinierte Task absichern.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Fordert einen Abbruch am Ende des aktuellen Frames an.

**Anwendungsfälle**

* Nach Abschluss des aktuellen Callbacks abbrechen.
* Abbrechen vermeiden, während ein Container geändert wird.
* Das Verhalten „Abbruch nach einem Durchlauf“ testen.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Fordert an, wenn irgendeine Eingabe einen Abbruch anfordert. Ein leeres `merged()` ist bereits angefordert.

**Anwendungsfälle**

* Ein Zeitlimit, einen UI-Abbruchbutton und ein Lebenszyklus-Signal kombinieren.
* Mehrere Systeme dieselbe Task stoppen lassen.
* Abbruchquellen für einen Screen zentralisieren.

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

Nicht-Vararg-Variante für ein Array aus INIT-Werten.

<a id="inspection"></a>

## Inspektion

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true`, sobald ein Abbruch angefordert wurde. Kehrt nie zu `false` zurück.

**Anwendungsfälle**

* Prüfen, ob die Bereinigung bereits ausgeführt wurde.
* Vermeiden, nach einem Abbruch weitere Arbeit einzuplanen.
* Den Zustand in Tests überprüfen.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Gibt einen Debugnamen wie `&"Cancel.timeout"` zurück. Der Name ist nicht eindeutig.

**Anwendungsfälle**

* Protokollierung.
* Debugger-Beschriftungen.
* Test-Assertions.
