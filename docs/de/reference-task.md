[Zurück zur Dokumentationsübersicht](index.md)

<a id="task-reference"></a>

# Task-Referenz

`Task` ist ein `Awaitable`, das einen zukünftig bestimmten Wert mit einer
kooperativen Abbruchquelle repräsentiert. Das Zustandsmodell finden Sie unter
[Konzepte](concepts.md).

```gdscript
var result: Variant = await task.wait(cancel)
```

Nachdem `wait()` zurückgekehrt ist, ist der Task stets abgeschlossen oder
abgebrochen. Ein abgeschlossener Task gibt sein Ergebnis zurück; ein
abgebrochener Task gibt `null` zurück.

<a id="constants"></a>

## Konstanten

| Konstante | Zweck |
| --- | --- |
| `Task.STATE_PENDING` | Ausstehend, keine Wartenden. |
| `Task.STATE_PENDING_WITH_WAITERS` | Ausstehend, mindestens ein Wartender. |
| `Task.STATE_COMPLETED` | Abgeschlossen; Ergebnis verfügbar. |
| `Task.STATE_CANCELED` | Abgebrochen; kein Ergebnis. |
| `Task.SKIP` | Platzhalter für gefilterte Signalargumente. |

<a id="method-index"></a>

## Methodenindex

| Methode | Rückgabe | Typischer Anwendungsfall |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Einen bekannten Wert umschließen. |
| [canceled](#taskcanceled) | `Task` | Fehler oder einen sofortigen Abbruch repräsentieren. |
| [never](#tasknever) | `Task` | Einen Zweig ausstehend halten, bis ein Abbruch eintrifft. |
| [with_operators](#taskwith_operators) | `Array` | Callback-/manuelle Fertigstellung überbrücken. |
| [from_method_name](#taskfrom_method_name) | `Task` | Auf eine Methode oder Coroutine anhand des Namens warten. |
| [from_method](#taskfrom_method) | `Task` | Auf ein `Callable` oder Lambda warten. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Auf eine benannte Methode mit festen Argumenten warten. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Dasselbe, mit Argumenten in einem Array. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Auf ein Callable mit festen Argumenten warten. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Dasselbe, mit Argumenten in einem Array. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Auf ein benanntes Signal warten. |
| [from_signal](#taskfrom_signal) | `Task` | Auf einen `Signal`-Wert warten. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Auf eine passende Signalauslösung warten. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Dasselbe, mit Filter in einem Array. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Auf ein passendes `Signal` warten. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Dasselbe, mit Filter in einem Array. |
| [from](#taskfrom) | `Task` | Einen dynamischen INIT-Wert normalisieren. |
| [from_v](#taskfrom_v) | `Task` | Dasselbe, mit dem INIT in einem Array. |
| [then_method_name](#taskthen_method_name) | `Task` | Mit einer benannten Methode fortfahren. |
| [then_method](#taskthen_method) | `Task` | Mit einem Callable fortfahren. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Mit einer gebundenen benannten Methode fortfahren. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Dasselbe, mit Argumenten in einem Array. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Mit einem gebundenen Callable fortfahren. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Dasselbe, mit Argumenten in einem Array. |
| [then](#taskthen) | `Task` | Eine dynamische Fortsetzung normalisieren. |
| [then_v](#taskthen_v) | `Task` | Dasselbe, mit der Fortsetzung in einem Array. |
| [all](#taskall) | `Task` | Auf alle Ergebnisse warten. |
| [all_v](#taskall_v) | `Task` | Dasselbe, mit einem Array. |
| [all_settled](#taskall_settled) | `Task` | Auf alle Ausgänge warten. |
| [all_settled_v](#taskall_settled_v) | `Task` | Dasselbe, mit einem Array. |
| [any](#taskany) | `Task` | Auf das erste abgeschlossene Ergebnis warten. |
| [any_v](#taskany_v) | `Task` | Dasselbe, mit einem Array. |
| [race](#taskrace) | `Task` | Auf den ersten entschiedenen Task warten. |
| [race_v](#taskrace_v) | `Task` | Dasselbe, mit einem Array. |
| [count](#taskcount) | `Task` | Abgeschlossene Eingaben zählen. |
| [count_v](#taskcount_v) | `Task` | Dasselbe, mit einem Array. |
| [index](#taskindex) | `Task` | Index der ersten abgeschlossenen Eingabe. |
| [index_v](#taskindex_v) | `Task` | Dasselbe, mit einem Array. |
| [delay](#taskdelay) | `Task` | Für eine Anzahl Sekunden schlafen. |
| [defer](#taskdefer) | `Task` | Am Ende der Deferred-Warteschlange fortsetzen. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Am Anfang des nächsten Idle-Frames fortsetzen. |
| [defer_idle](#taskdefer_idle) | `Task` | Am Ende des nächsten Idle-Frames fortsetzen. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Am Anfang des nächsten Physik-Frames fortsetzen. |
| [defer_physics](#taskdefer_physics) | `Task` | Am Ende des nächsten Physik-Frames fortsetzen. |
| [unwrap](#taskunwrap) | `Task` | Verschachtelte Awaitable-Ergebnisse abflachen. |
| [load](#taskload) | `Task` | Eine Ressource in einem Worker-Thread laden. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | `all_v` in einem Aufruf abwarten. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | `all_settled_v` in einem Aufruf abwarten. |
| [wait_any_v](#taskwait_any_v) | `Variant` | `any_v` in einem Aufruf abwarten. |
| [wait_race_v](#taskwait_race_v) | `Variant` | `race_v` in einem Aufruf abwarten. |
| [wait_count_v](#taskwait_count_v) | `Variant` | `count_v` in einem Aufruf abwarten. |
| [wait_index_v](#taskwait_index_v) | `Variant` | `index_v` in einem Aufruf abwarten. |
| [wait_delay](#taskwait_delay) | `Variant` | `delay` in einem Aufruf abwarten. |
| [wait_defer](#taskwait_defer) | `Variant` | `defer` in einem Aufruf abwarten. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | `defer_idle_frame` in einem Aufruf abwarten. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | `defer_idle` in einem Aufruf abwarten. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | `defer_physics_frame` in einem Aufruf abwarten. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | `defer_physics` in einem Aufruf abwarten. |
| [wait](#taskwait) | `Variant` | Diesen Task abwarten. |
| [is_pending](#taskis_pending) | `bool` | Den ausstehenden Zustand prüfen. |
| [is_completed](#taskis_completed) | `bool` | Den abgeschlossenen Zustand prüfen. |
| [is_canceled](#taskis_canceled) | `bool` | Den abgebrochenen Zustand prüfen. |
| [get_state](#taskget_state) | `int` | Die exakte Zustandskonstante lesen. |
| [get_name](#taskget_name) | `StringName` | Den Debug-Namen lesen. |

<a id="creation"></a>

## Erstellung

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Erstellt einen bereits abgeschlossenen Task.

**Anwendungsfälle**

* Einen synchronen Wert aus einer Funktion zurückgeben, die ansonsten `Task` zurückgibt.
* Eine `then`-Kette initialisieren.
* Einen Standard- oder Fallback-Wert bereitstellen.
* Tests schreiben, die nicht warten müssen.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Erstellt einen bereits abgebrochenen Task. `wait()` gibt `null` zurück.

**Anwendungsfälle**

* Eine fehlgeschlagene Validierung oder einen nicht verfügbaren Vorgang repräsentieren.
* Eine Kette kurzschließen.
* Abbruchpfade testen.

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

Erstellt einen Task, der von selbst nie abgeschlossen wird.

**Anwendungsfälle**

* Einen Zweig ausstehend halten, bis eine andere Quelle ihn abbricht.
* Timeout- und Abbruchverhalten testen.
* Einen Platzhalter-Slot in einer Komposition halten.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Gibt `[task, complete: Callable, cancel: Callable]` zurück.

**Anwendungsfälle**

* Eine API umschließen, die den Abschluss über einen Callback meldet.
* Ein Editor-Tool einen Task manuell abschließen lassen.
* Einen benutzerdefinierten Ereignis-Bridge ohne Klasse erstellen.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Rufen Sie genau einmal entweder `complete` oder `cancel` auf.

<a id="methods-and-callables"></a>

## Methoden und Callables

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Ruft die benannte Methode auf und verwendet ihren Rückgabewert als Ergebnis. Eine
Methode mit einem zusätzlichen `Callable`-Argument erhält das Abbruch-Callable
des Tasks.

**Anwendungsfälle**

* Eine vorhandene Coroutine wie `load_level()` umschließen.
* Der üblichen Konvention einer `wait()`-Methode folgen (der Standardname).
* Eine lang laufende Methode in einen zusammensetzbaren Wert umwandeln.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Ruft ein `Callable` direkt auf.

**Anwendungsfälle**

* Ein Inline-Lambda verwenden.
* Ein in einer Variable gespeichertes Callable umschließen.
* Eine Objektreferenz vermeiden, wenn das Callable bereits eine enthält.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Ruft eine benannte Methode mit vorangestellten Argumenten auf.

**Anwendungsfälle**

* Eine parametrisierte Methode wiederverwenden.
* Partielle Anwendung (`load("a")`, `load("b")`).
* Die Aufrufstelle in einer Komposition kurz halten.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Nicht-Vararg-Variante für ein Argument-Array. Verwenden Sie sie, wenn Argumente
dynamisch aufgebaut werden.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Ruft ein Callable mit vorangestellten Argumenten auf.

**Anwendungsfälle**

* Den Empfänger und die Argumente an ein Lambda binden.
* Ein allgemeines Callable in einen Vorgang ohne Argumente umwandeln.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Nicht-Vararg-Variante für ein Argument-Array.

<a id="signals"></a>

## Signale

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Wartet auf die nächste Auslösung des benannten Signals. Das Ergebnis ist ein
`Array` der Signalargumente.

**Anwendungsfälle**

* Auf eine einmalige Benachrichtigung warten.
* Auf ein Abschlusssignal von UI/Animation/Audio warten.
* Einer `completed`-Signalkonvention folgen (der Standardname).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Wartet auf einen `Signal`-Wert.

**Anwendungsfälle**

* Der Aufrufer besitzt bereits ein Signalobjekt.
* Ein Signal durch eine generische API übergeben.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Wartet auf eine Signalauslösung, deren Argumente zum Filter passen.

**Anwendungsfälle**

* Auf eine bestimmte Entitäts-ID warten.
* Auf einen bestimmten Zustandsübergang warten.
* Unzusammenhängende Auslösungen ignorieren.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Nicht-Vararg-Variante für ein Filter-Array.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Gefilterte Variante, die einen `Signal`-Wert entgegennimmt.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Nicht-Vararg-Variante für ein Filter-Array.

<a id="normalization"></a>

## Normalisierung

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Normalisiert einen dynamischen INIT-Wert in einen Task. Siehe die
[INIT-Tabelle](concepts.md#init-normalization).

**Anwendungsfälle**

* Eine generische API erstellen, die einen Wert, ein Callable, ein Signal oder einen Task akzeptiert.
* Konfiguration in eine Task-Quelle deserialisieren.
* Vom Plugin bereitgestellte Task-Beschreibungen unterstützen.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

Nicht-Vararg-Variante von `from`.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Fortsetzungen

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Führt eine benannte Methode aus, nachdem dieser Task abgeschlossen wurde.

**Anwendungsfälle**

* Sequenzielle Pipeline: laden → parsen → anwenden.
* Ein Ergebnis nachbearbeiten, ohne Awaits zu verschachteln.
* Jeden Schritt als benannte Methode beibehalten.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Wenn dieser Task abgebrochen wird, wird die Fortsetzung nicht aufgerufen und der
zurückgegebene Task ist abgebrochen.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Führt ein Callable aus, nachdem dieser Task abgeschlossen wurde.

**Anwendungsfälle**

* Inline-Transformation.
* Ein Ergebnis in eine andere Form umwandeln.
* Eine Coroutine starten, die das vorherige Ergebnis benötigt.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Führt nach Abschluss eine benannte Methode mit vorangestellten Argumenten aus.

**Anwendungsfälle**

* Eine parametrisierte Nachbearbeitungsmethode wiederverwenden.
* Konfiguration an den nächsten Schritt übergeben.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Nicht-Vararg-Variante für ein Argument-Array.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Führt nach Abschluss ein Callable mit vorangestellten Argumenten aus.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Nicht-Vararg-Variante für ein Argument-Array.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normalisiert eine dynamische Fortsetzung. Sie akzeptiert einen Wert, einen Task,
ein Objekt mit einer `wait()`-Methode, ein Callable oder eine zusammengesetzte
Beschreibung.

**Anwendungsfälle**

* Pipelines aus Daten erstellen.
* Mit einem einfachen Wert fortfahren, wenn keine Arbeit erforderlich ist.
* An die passende `then_*`-Variante weiterleiten.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

Nicht-Vararg-Variante von `then`.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Kombinatoren

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Wartet, bis alle Eingaben abgeschlossen sind. Ergebnis: `Array` der Ergebnisse in
Eingabereihenfolge. Bricht ab, wenn eine Eingabe abbricht. Eine leere Eingabe wird
mit `[]` abgeschlossen.

**Anwendungsfälle**

* Unabhängige Arbeit parallel ausführen.
* Mehrere Ressourcen laden, bevor eine Szene betreten wird.
* Ergebnisse von mehreren Diensten sammeln.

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

Nicht-Vararg-Variante von `all`.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Wartet, bis alle Eingaben entschieden sind, ob abgeschlossen oder abgebrochen.
Ergebnis: `Array` von `Task`-Objekten. Wird niemals aufgrund einer Eingabe
abgebrochen.

**Anwendungsfälle**

* Alle Aufräum- oder Validierungsschritte ausführen, auch wenn einige fehlschlagen.
* Erfolg/Fehler pro Element melden.
* Fehler untersuchen, ohne den Batch abzubrechen.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Nicht-Vararg-Variante von `all_settled`.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Wird mit dem Ergebnis der ersten **abgeschlossenen** Eingabe abgeschlossen. Bricht
ab, wenn alle Eingaben abbrechen. Eine leere Eingabe bricht ab.

**Anwendungsfälle**

* Die schnellste erfolgreiche Antwort nehmen.
* Mehrere Mirrors oder Caches ausprobieren.
* Auf eines von mehreren alternativen Signalen warten.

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

Nicht-Vararg-Variante von `any`.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Wird abgeschlossen, wenn die erste Eingabe **entschieden** ist, selbst wenn diese
Eingabe abgebrochen wurde. Das Ergebnis ist die entschiedene Eingabe als `Task`.
Eine leere Eingabe bleibt für immer ausstehend.

**Anwendungsfälle**

* Erkennen, welcher Vorgang zuerst beendet wurde, einschließlich Fehlern.
* Ein First-to-Finish-Muster implementieren, bei dem auch ein Fehler eine Information ist.
* Mit `Cancel.timeout` kombinieren, wenn ein ausstehendes leeres Race begrenzt werden muss.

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

Nicht-Vararg-Variante von `race`.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Wartet, bis alle Eingaben entschieden sind, und gibt die Anzahl der abgeschlossenen
Eingaben zurück.

**Anwendungsfälle**

* Melden, wie viele von N Vorgängen erfolgreich waren.
* Teilerfolg bewerten.
* Batch-Ergebnisse aggregieren, ohne jeden Task zu behalten.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

Nicht-Vararg-Variante von `count`.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Wird mit dem nullbasierten Index der ersten abgeschlossenen Eingabe abgeschlossen.
Bricht ab, wenn alle Eingaben abbrechen. Eine leere Eingabe bricht ab.

**Anwendungsfälle**

* Wissen, welche Alternative erfolgreich war.
* Eine passende Ressource oder einen passenden Endpunkt anhand der Position auswählen.
* Diagnostizieren, welches Signal zuerst ausgelöst wurde.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Nicht-Vararg-Variante von `index`.

<a id="timing"></a>

## Zeitsteuerung

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Wartet `timeout` Sekunden. Das Ergebnis ist `timeout`. Negative Timeouts brechen
ab; null wird sofort mit `0.0` abgeschlossen.

**Anwendungsfälle**

* Taktung: Abklingzeiten, Animationsverzögerungen, Retry-Backoff.
* Einen Fallback nach einem Timeout mit `Task.any` bereitstellen.
* Den Task, auf den gewartet wird, selbst mit `Cancel.timeout` abbrechen.
* Verzögerung, bevor eine Pipeline fortgesetzt wird.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Wird am Ende der aktuellen Deferred-Aufrufwarteschlange abgeschlossen. Ergebnis:
`null`.

**Anwendungsfälle**

* Das aktuelle Signal/den aktuellen Callback beenden lassen, bevor fortgefahren wird.
* Vermeiden, einen Container erneut zu betreten, während er geändert wird.
* Eine lange synchrone Schleife in Durchgänge aufteilen.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Wird am Anfang des nächsten Idle-Frames abgeschlossen. Ergebnis: Prozess-Delta.

**Anwendungsfälle**

* Auf einen gerenderten Frame warten.
* Mit `_process`-gesteuerten Visuals synchronisieren.
* Zeitmessungen in Tests.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Wird am Ende des nächsten Idle-Frames abgeschlossen. Ergebnis: Prozess-Delta.

**Anwendungsfälle**

* Warten, bis die gesamte Idle-Verarbeitung für den Frame ausgeführt wurde.
* Arbeit aufschieben, bis Layout-/Animationsaktualisierungen abgeschlossen sind.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Wird am Anfang des nächsten Physik-Frames abgeschlossen. Ergebnis: Physik-Delta.

**Anwendungsfälle**

* Mit der Physikverarbeitung synchronisieren.
* Die Zeitsteuerung von Physik-Frames messen.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Wird am Ende des nächsten Physik-Frames abgeschlossen. Ergebnis: Physik-Delta.

**Anwendungsfälle**

* Auf die Physikauflösung warten, bevor fortgefahren wird.
* Änderungen aufschieben, bis die Physik-Callbacks abgeschlossen sind.

<a id="results"></a>

## Ergebnisse

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Entpackt verschachtelte `Awaitable`-Ergebnisse. `0` umschließt den aktuellen Task
ohne Entpacken; eine negative Tiefe bricht ab.

**Anwendungsfälle**

* Eine Methode gibt einen `Task` zurück und der Aufrufer möchte dessen Wert.
* Verschachtelte Kompositionen abflachen.
* Eine heterogene API normalisieren.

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

Lädt eine Ressource in einem Worker-Thread. Wird mit der Ressource abgeschlossen
oder bricht bei einem Fehler ab.

**Anwendungsfälle**

* Szenen/Ressourcen laden, ohne den Hauptthread zu blockieren.
* Mehrere Ressourcen parallel mit `all` laden.
* Assets vor einem Übergang vorladen.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

Die HTTP-Factories verwenden dasselbe Ergebnisformat:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Ein negativer Timeout bricht ab; `0` bedeutet kein Timeout. Fehlerstatuscodes wie
`404` werden weiterhin mit einer Antwort abgeschlossen; nur Anfragefehler und
Timeouts brechen ab.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Anwendungsfälle:** JSON-/API-Daten abrufen, einen Endpunkt pollen, eine Datei
herunterladen.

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

**Anwendungsfälle:** Prüfen, ob eine Ressource existiert, Header lesen, ohne den
Body herunterzuladen.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Anwendungsfälle:** Ein Formular absenden, eine Ressource erstellen, JSON senden
(`body` als String).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Anwendungsfälle:** Eine Ressource ersetzen, ein vollständiges Dokument
hochladen.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Anwendungsfälle:** Eine Ressource entfernen, einen Body mit der Löschanfrage
senden.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Anwendungsfälle:** Erlaubte Methoden ermitteln (Preflight im CORS-Stil),
API-Fähigkeiten prüfen.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Anwendungsfälle:** Eine Ressource teilweise aktualisieren, ein minimales
Änderungsdokument senden.

<a id="wait-helpers"></a>

## Wait-Hilfsmethoden

Diese erstellen einen Task und warten in einem Aufruf darauf. Jede akzeptiert ein
optionales `cancel: Cancel` als letztes Argument. Verwenden Sie sie, wenn Sie den
Task danach nicht untersuchen müssen; erstellen Sie den Task explizit, wenn Sie
`is_completed()` / `is_canceled()` benötigen.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wartet auf `all_v`. Gibt das Ergebnis-Array oder `null` zurück, wenn abgebrochen
wurde.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wartet auf `all_settled_v`. Gibt ein Array von Tasks oder `null` zurück, wenn
abgebrochen wurde.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wartet auf `any_v`. Gibt das erste abgeschlossene Ergebnis oder `null` zurück,
wenn abgebrochen wurde.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wartet auf `race_v`. Gibt den ersten entschiedenen Task oder `null` zurück, wenn
der äußere Wait abgebrochen wird.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wartet auf `count_v`. Gibt die Anzahl der abgeschlossenen Eingaben oder `null`
zurück, wenn abgebrochen wurde.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Wartet auf `index_v`. Gibt den Index der ersten abgeschlossenen Eingabe oder
`null` zurück, wenn abgebrochen wurde.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Wartet auf `delay`. Gibt den Verzögerungswert oder `null` zurück, wenn abgebrochen
wurde.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Wartet auf `defer`. Gibt `null` zurück, unabhängig davon, ob er abgeschlossen oder
abgebrochen wurde; verwenden Sie `Task.defer()` direkt, wenn Sie unterscheiden
müssen.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Wartet auf `defer_idle_frame`. Gibt das Prozess-Delta oder `null` zurück, wenn
abgebrochen wurde.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Wartet auf `defer_idle`. Gibt das Prozess-Delta oder `null` zurück, wenn
abgebrochen wurde.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Wartet auf `defer_physics_frame`. Gibt das Physik-Delta oder `null` zurück, wenn
abgebrochen wurde.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Wartet auf `defer_physics`. Gibt das Physik-Delta oder `null` zurück, wenn
abgebrochen wurde.

<a id="inspection"></a>

## Inspektion

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Wartet, bis der Task entschieden ist. Gibt das Ergebnis oder `null` zurück, wenn
abgebrochen wurde.

**Anwendungsfälle**

* Ein Signal-/Methodenergebnis lesen.
* Eine Komposition abwarten.
* Einen Timeout oder eine externe Abbruchquelle anwenden.

Muss mit `await` verwendet werden. Wenn der Task bereits entschieden ist, wird
sofort zurückgekehrt.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true`, solange weder abgeschlossen noch abgebrochen.

**Anwendungsfälle**

* Doppelte Arbeit vermeiden.
* Entscheiden, ob ein Task noch eine Abbruchquelle benötigt.
* Den Anfangszustand in Tests prüfen.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true`, wenn ein Ergebnis verfügbar ist.

**Anwendungsfälle**

* Ein abgeschlossenes `null`-Ergebnis von einem Abbruch unterscheiden.
* Einen Task nach dem Fortsetzen prüfen.
* Ein Batch-Ergebnis validieren.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true`, wenn der Task abgebrochen wurde.

**Anwendungsfälle**

* Timeout/Fehler melden.
* Aufräumlogik verzweigen.
* Abbruch in Tests prüfen.

### Task.get_state

```gdscript
func get_state() -> int
```

Gibt eine der Konstanten `Task.STATE_*` zurück.

**Anwendungsfälle**

* Protokollierung und Diagnose.
* Beide ausstehenden Zustände unterscheiden.
* Protokollcode, der den Zustand serialisiert.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Gibt einen Debug-Namen wie `&"Task.delay"` zurück. Der Name ist nicht eindeutig.

**Anwendungsfälle**

* Logmeldungen.
* Debugger-Beschriftungen.
* Test-Assertions.
