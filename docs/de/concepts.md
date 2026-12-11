[Zurück zum Dokumentationsindex](index.md)

<a id="concepts"></a>

# Konzepte

Diese Seite erklärt das Modell hinter der API. Für Details zu einzelnen Methoden siehe
[Task-Referenz](reference-task.md) und [Cancel-Referenz](reference-cancel.md).

## Awaitable

`Awaitable` ist die minimale Schnittstelle:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` muss mit `await` aufgerufen werden. Sie gibt zurück:

* das Ergebnis, wenn der Vorgang **abgeschlossen** wurde;
* `null`, wenn der Vorgang **abgebrochen** wurde.

`Task` ist die wichtigste Implementierung. Implementiere `Awaitable` nicht direkt; leite
stattdessen von [CustomTask](reference-custom.md) ab.

<a id="task-lifecycle"></a>

## Task-Lebenszyklus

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

Ein `Task` befindet sich immer in genau einem Zustand:

| Konstante | Wert | Bedeutung | Endgültig |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Noch kein Ergebnis, kein Aufrufer wartet. | Nein |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Noch kein Ergebnis, mindestens ein Aufrufer befindet sich in `wait()`. | Nein |
| `Task.STATE_COMPLETED` | 2 | Das Ergebnis ist verfügbar. | Ja |
| `Task.STATE_CANCELED` | 3 | Es gibt kein Ergebnis. | Ja |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Sobald ein Task abgeschlossen oder abgebrochen ist, ändert er sich nie wieder. Nach
`await task.wait(...)` ist der Task immer entweder abgeschlossen oder abgebrochen.

<a id="reading-the-result"></a>

### Das Ergebnis auslesen

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Ein abgeschlossener Task darf legitimerweise `null` zurückgeben. Wenn `null` ein gültiges Ergebnis ist,
prüfe nach dem `await` immer `is_completed()` / `is_canceled()`. Dasselbe gilt
für `all_settled()`, das ein Array von `Task`-Objekten statt Rohwerten zurückgibt.

<a id="inspection"></a>

### Überprüfung

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Verwende `is_pending()`, statt manuell mit beiden Pending-Konstanten zu vergleichen.

<a id="cancellation"></a>

## Abbruch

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

`Cancel` ist eine Einweg-Anforderung:

```text
pending -> requested (terminal)
```

Sie ist kooperativ. Ein Task beobachtet den an `wait()` übergebenen Cancel:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Wenn der Cancel den Abbruch anfordert, während der Task aussteht:

1. `wait()` gibt `null` zurück.
2. Der Task-Zustand wird `STATE_CANCELED`.
3. Alle Ressourcen, die dem Task gehören, werden finalisiert.

Wenn der Task bereits abgeschlossen ist, verwirft ein bereits angeforderter Cancel das Ergebnis nicht;
`wait()` gibt das gespeicherte Ergebnis sofort zurück.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### Abbruch gehört zum Task, nicht nur zum Warten

Das Abbrechen eines Wartens bricht den Task ab. Das ist beabsichtigt: Ein abgebrochener `Task` ist
ein feststehender Wert, den andere Tasks beobachten können. Außerdem bedeutet es, dass ein Task nach
dem Abbruch seines Wartens nicht wiederverwendet werden sollte.

<a id="combining-cancellation-sources"></a>

### Abbruchquellen kombinieren

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

Ein leeres `Cancel.merged()` ist bereits angefordert. `Cancel.merged(a, b)` wird
angefordert, sobald eine beliebige Eingabe angefordert wird.

<a id="propagating-cancellation-through-a-chain"></a>

### Abbruch durch eine Kette propagieren

Wenn ein Task auf einen anderen Task wartet und das Kind stoppen soll, sobald der übergeordnete Task
seinen Endzustand erreicht, verwende `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Der zurückgegebene Cancel wird angefordert, wenn der übergeordnete Task **abgeschlossen** wird **oder**
abbricht. Das verhindert verwaiste Kind-Waits, wenn nur ein Zweig einer Komposition benötigt wird.

Für einen benutzerdefinierten Task, der auf einen anderen `CustomTask` wartet, verwende
`temporary_wait(self)` / `temporary_release(self)` statt `wait()`. Siehe
[Benutzerdefinierte Tasks und Cancels](reference-custom.md).

<a id="task-sources"></a>

## Task-Quellen

<a id="completed-canceled-and-never"></a>

### Abgeschlossen, abgebrochen und niemals

| Factory | Zustand | Ergebnis |
| --- | --- | --- |
| `Task.completed(value)` | Abgeschlossen | `value` |
| `Task.canceled()` | Abgebrochen | `null` |
| `Task.never()` | Ausstehend | Wird ohne einen `Cancel` niemals abgeschlossen |
| `Task.with_operators()` | Ausstehend | Wird durch die zurückgegebenen Callables in den Endzustand versetzt |

`Task.with_operators()` gibt `[task, complete, cancel]` zurück. Rufe genau eines von
`complete` oder `cancel` auf, und zwar nur einmal.

<a id="methods-and-coroutines"></a>

### Methoden und Coroutinen

`Task.from_method` / `from_method_name` rufen die Methode auf und verwenden ihren Rückgabewert
als Ergebnis. Eine Methode kann eine Coroutine sein (verwende darin `await`).

Wenn die Methode ein zusätzliches `Callable` als letztes Argument akzeptiert, übergibt der Task
sein Abbruch-Callable:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Gebundene Varianten stellen die übergebenen Argumente voran:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Signale

Ein signalgestützter Task wird bei der nächsten Emission abgeschlossen. Sein Ergebnis ist ein `Array`
der Signalargumente:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Gefilterte Varianten warten auf eine passende Emission:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* Die Filtergröße muss mit der Anzahl der Signalargumente übereinstimmen.
* `Task.SKIP` / `Cancel.SKIP` passt auf jeden Wert für dieses Argument.
* Ohne Filter gewinnt die erste Emission.

<a id="delay-and-frame-boundaries"></a>

### Verzögerung und Frame-Grenzen

| Factory | Wird abgeschlossen bei | Ergebnis |
| --- | --- | --- |
| `Task.delay(t)` | Nach `t` Sekunden | `t` |
| `Task.defer()` | Ende der aktuellen Deferred-Warteschlange | `null` |
| `Task.defer_idle_frame()` | Beginn des nächsten Idle-Frames | Prozess-Delta |
| `Task.defer_idle()` | Ende des nächsten Idle-Frames | Prozess-Delta |
| `Task.defer_physics_frame()` | Beginn des nächsten Physics-Frames | Physik-Delta |
| `Task.defer_physics()` | Ende des nächsten Physics-Frames | Physik-Delta |

`Task.delay` mit einem negativen Timeout gibt einen abgebrochenen Task zurück; bei null wird sofort
mit `0.0` abgeschlossen. `ignore_pause` und `ignore_time_scale` werden an
den zugrunde liegenden `SceneTreeTimer` weitergegeben.

<a id="resource-loads-and-http"></a>

### Ressourcenladen und HTTP

`Task.load` verwendet einen Worker-Thread und wird mit der geladenen Ressource abgeschlossen.
`Task.http_*` verwendet `HTTPRequest` und wird mit einem Ergebnis-Dictionary abgeschlossen:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Beide brechen bei einem Fehler ab. HTTP-Fehlerstatuscodes wie `404` schließen weiterhin
mit einem Response-Body ab; nur Anfragefehler und Timeouts brechen den Task ab.

<a id="composition-semantics"></a>

## Semantik der Komposition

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

Wird abgeschlossen, wenn **alle** Eingaben abgeschlossen sind. Das Ergebnis ist ein `Array` in
Eingabereihenfolge. Bricht ab, wenn eine beliebige Eingabe abbricht. Eine leere Eingabe wird
mit `[]` abgeschlossen.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Wird abgeschlossen, wenn **alle** Eingaben in einen Endzustand übergegangen sind, egal ob abgeschlossen
oder abgebrochen. Das Ergebnis ist ein `Array` von `Task`-Objekten. Eine leere Eingabe wird
mit `[]` abgeschlossen.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Wird mit dem Ergebnis der **ersten abgeschlossenen** Eingabe abgeschlossen. Bricht ab, wenn alle
Eingaben abbrechen. Eine leere Eingabe bricht sofort ab.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Wird abgeschlossen, wenn **irgendeine** Eingabe in einen Endzustand übergeht, auch eine abgebrochene
Eingabe. Das Ergebnis ist die Eingabe im Endzustand als `Task`, nicht ihr Rohwert. Eine leere
Eingabe bleibt für immer ausstehend.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Unterschied zu `any`: `any` wartet auf einen **abgeschlossenen** Wert und ignoriert
abgebrochene Eingaben, bis alle abbrechen; `race` akzeptiert die erste Eingabe im **Endzustand**,
selbst eine abgebrochene.

<a id="count-and-index"></a>

### count und index

`count` wird mit der Anzahl der abgeschlossenen Eingaben abgeschlossen, nachdem alle Eingaben
in einen Endzustand übergegangen sind. `index` wird mit dem nullbasierten Index der ersten
abgeschlossenen Eingabe abgeschlossen und bricht ab, wenn alle Eingaben abbrechen.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Zusammenfassung für leere Eingaben

| Factory | Verhalten bei leerer Eingabe |
| --- | --- |
| `all` | wird mit `[]` abgeschlossen |
| `all_settled` | wird mit `[]` abgeschlossen |
| `any` | abgebrochen |
| `race` | für immer ausstehend |
| `count` | wird mit `0` abgeschlossen |
| `index` | abgebrochen |
| `Cancel.merged` | sofort angefordert |

<a id="init-normalization"></a>

## INIT-Normalisierung

`Task.from(...)` normalisiert seine Argumente mit dieser Priorität. Niedrigere Zeilen haben
eine niedrigere Priorität.

| INIT | Weiterleitung |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name`, falls die Methode existiert, andernfalls `from_filtered_signal_name`, falls das Signal existiert |
| `Object, String` | `from_method_name`, falls die Methode existiert, andernfalls `from_signal_name`, falls das Signal existiert |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | umschließt den Task; ein bereits abgebrochener Task wird abgebrochen |
| `Object` | `from_method_name(object, &"wait")`, falls es `wait()` besitzt, andernfalls `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Einfacher Wert | `completed(value)` |

`Task.then(...)` verwendet dieselbe Idee, leitet aber an die entsprechenden
`then_*`-Methoden weiter.

`Cancel.from(...)` hat seine eigene Normalisierung:

| INIT | Weiterleitung |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | umschließt ihn; ein bereits angeforderter Cancel wird angefordert |
| `Object` | `from_signal_name(object, &"completed")` |
| Leer | `canceled()` |
| Alles andere | angeforderter Cancel (und eine Fehlermeldung) |

<a id="monitoring-and-deadlocks"></a>

## Überwachung und Deadlocks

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

Benutzerdefinierte Tasks und Cancels, die unendlich lange warten können, sollten von
`MonitoredCustomTask` / `MonitoredCustomCancel` abgeleitet werden und
`is_indefinitely_pending()` implementieren.

Das Add-on prüft ausstehende überwachte Objekte einmal pro Frame. Ein Deadlock wird erst bestätigt,
nachdem `is_indefinitely_pending()` bei `godot_task/monitor/confirm_frames` aufeinanderfolgenden
Prüfungen `true` zurückgegeben hat (Standard: `2`). Wenn er bestätigt wurde:

* ein überwachter Task wird über `release_cancel()` abgebrochen;
* ein überwachter Cancel wird über `request()` angefordert.

Nach einer Erkennung kann der Monitor bis zu
`godot_task/monitor/max_recursion` nachfolgende Patrouillen im selben Frame ausführen, um
Tasks in einen Endzustand zu versetzen, die von dem blockierten Task abhängen.

Die Überwachung wird durch die Projekteinstellungen `godot_task/monitor/*` gesteuert. Sie ist ein
Sicherheitsnetz für Fehler, kein normaler Kontrollflussmechanismus.

<a id="errors-and-debug-settings"></a>

## Fehler und Debug-Einstellungen

Factory-Methoden validieren ihre Eingaben. Bei einem Fehler geben sie eine Add-on-Meldung aus
(es sei denn, `godot_task/debug/suppress_error_message` ist aktiviert) und geben anstelle
einer ausgelösten Exception einen abgebrochenen Task/Cancel zurück.

Strikte Methoden- und Signalvalidierung kann Signaturen frühzeitig ablehnen:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Interne Klassen

Klassen und Dateien, deren Namen mit einem Unterstrich beginnen (zum Beispiel
`_Autoload.gd`, `_Completed.gd`, `_From*.gd`), sind Implementierungsdetails.
Verwende stattdessen die öffentlichen Factories und Erweiterungsbasen.
