[Zurück zum Dokumentationsindex](index.md)

<a id="custom-tasks-and-cancels"></a>

# Benutzerdefinierte Tasks und Abbrüche

Die integrierten Factories decken die meisten Fälle ab. Wenn ein externes Ereignis oder eine externe Ressource einen eigenen Typ benötigt, leiten Sie von diesen Klassen ab.

| Basisklasse | Verwenden Sie sie, wenn |
| --- | --- |
| `CustomTask` | Sie eine benutzerdefinierte `Task`-Implementierung benötigen. |
| `CustomCancel` | Sie eine benutzerdefinierte Abbruchquelle benötigen. |
| `MonitoredCustomTask` | Ein benutzerdefinierter Task kann in einen Deadlock geraten und sollte erkannt werden. |
| `MonitoredCustomCancel` | Ein benutzerdefinierter Abbruch kann hängen bleiben und sollte erkannt werden. |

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

`CustomTask` implementiert die Buchführung von `Task`. Sie stellen bereit:

* einen Debugnamen, der an den Konstruktor übergeben wird;
* das Ereignis, das `release_complete(result)` oder `release_cancel()` aufruft;
* die Bereinigung in `finalize()`.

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

### Regeln

* Rufen Sie `release_complete` oder `release_cancel` **genau einmal** auf.
* `finalize()` wird genau einmal aufgerufen, nachdem der Task beendet ist. Rufen Sie es nicht selbst auf.
* Trennen Sie Signalverbindungen und geben Sie Ressourcen in `finalize()` frei.
* Ein `CustomTask` startet als ausstehend. Er wird nicht abgeschlossen, bis Sie ihn freigeben.
* Wenn Sie auf einen anderen `CustomTask` warten, verwenden Sie `temporary_wait` / `temporary_release`.
* Wenn Sie auf einen einfachen `Task` warten, übergeben Sie `get_cascade_cancel()` als Abbruch.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Gibt den an `super(name)` übergebenen Namen zurück. Implementiert `Task.get_name`.

**Anwendungsfälle:** Logs, Debugger-Beschriftungen, Test-Assertions.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Gibt den von `CustomTask` verwalteten Zustand zurück.

**Anwendungsfälle:** Diagnose und Logging, die den genauen Zustand benötigen.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Gibt einen gemeinsam genutzten Abbruch zurück, der angefordert wird, wenn dieser Task beendet wird – sei es durch Abschluss oder durch Abbruch.
Wenn die Aufgabe bereits abgeschlossen ist, ist der zurückgegebene Abbruch bereits angefordert.

**Anwendungsfälle**

* Übergeben Sie ihn an `wait(cancel)` eines untergeordneten `Task`, damit der untergeordnete Task stoppt, wenn der übergeordnete Task beendet wird.
* Verhindern Sie verwaiste Wartevorgänge in Kombinatoren und benutzerdefinierten Tasks.
* Stoppen Sie Hintergrundarbeit, wenn nur noch das Ergebnis des übergeordneten Tasks benötigt wird.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Fordern Sie den zurückgegebenen Abbruch nicht manuell an.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Wartet, bis `release_complete` oder `release_cancel` aufgerufen wird. Eine Abbruchanforderung bricht diesen Task über `release_cancel` ab.

**Anwendungsfälle:** Aufrufer warten auf einen benutzerdefinierten Task genauso wie auf einen integrierten Task.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Speichert das Ergebnis, wechselt in den abgeschlossenen Zustand und weckt wartende Aufrufer.

**Anwendungsfälle**

* Schließen Sie ab, wenn eine externe Operation erfolgreich verläuft.
* Veröffentlichen Sie den endgültigen Wert einer manuellen Pipeline.
* Geben Sie einen Wert von einer benutzerdefinierten Ereignisbrücke zurück.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Wechselt in den abgebrochenen Zustand und weckt wartende Aufrufer. `wait()` gibt `null` zurück.

**Anwendungsfälle**

* Lassen Sie eine externe Operation fehlschlagen.
* Brechen Sie ab, wenn ein erforderliches Objekt verschwindet.
* Implementieren Sie einen benutzerdefinierten Timeout oder Validierungsfehler.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Wartet auf einen anderen `CustomTask`, ohne den Abbruch des Aufrufers dort zu registrieren. Übergeben Sie `self` als `object`.

**Anwendungsfälle**

* Kombinieren Sie benutzerdefinierte Tasks, ohne die wartenden Aufrufer des inneren Tasks zu stören.
* Warten Sie von mehreren benutzerdefinierten Tasks aus auf einen gemeinsam genutzten Task.
* Geben Sie einen bestimmten wartenden Aufrufer mit `temporary_release` frei.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Jeder Aufruf muss mit `temporary_release` gepaart werden, normalerweise in `finalize()`.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Gibt den von `temporary_wait(object)` erzeugten Wartevorgang frei. Eine Freigabe, die vor `temporary_wait` erfolgt, wird gespeichert, sodass der Wartevorgang sofort zurückkehrt.

**Anwendungsfälle**

* Brechen Sie eine Abhängigkeit ab, ohne den inneren Task abzubrechen.
* Räumen Sie in `finalize()` auf.
* Lassen Sie einen Task abschließen, während seine abhängigen Tasks verworfen werden.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Aufräum-Hook, der genau einmal aufgerufen wird, wenn der Task beendet wird.

**Anwendungsfälle**

* Signale trennen.
* Worker-Knoten/Timer freigeben.
* `temporary_wait`-Referenzen freigeben.

Rufen Sie ihn nicht direkt auf.

<a id="complete-example-signal-backed-custom-task"></a>

### Vollständiges Beispiel: signalgestützter benutzerdefinierter Task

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

### Vollständiges Beispiel: Kombinieren benutzerdefinierter Tasks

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

`CustomCancel` implementiert die Buchführung von `Cancel`. Sie stellen bereit:

* einen Debugnamen, der an den Konstruktor übergeben wird;
* das Ereignis, das `request()` aufruft;
* die Bereinigung in `finalize()`.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Regeln

* Rufen Sie `request()` auf, wenn das Ereignis eintritt. Spätere Aufrufe werden ignoriert.
* `requested` wird einmal ausgelöst.
* `finalize()` wird genau einmal nach der Anforderung aufgerufen. Rufen Sie es nicht selbst auf.
* Trennen Sie Signalverbindungen und geben Sie Ressourcen in `finalize()` frei.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Gibt zurück, ob ein Abbruch angefordert wurde.

**Anwendungsfälle:** Vermeiden Sie, nach einem Abbruch neue Arbeit zu starten; prüfen Sie den Zustand in Tests; sichern Sie die Bereinigung ab.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Gibt den an `super(name)` übergebenen Namen zurück.

**Anwendungsfälle:** Logs, Debugger-Beschriftungen, Test-Assertions.

### CustomCancel.request

```gdscript
func request() -> void
```

Fordert einen Abbruch an, löst `requested` aus und ruft `finalize()` einmal auf.

**Anwendungsfälle**

* Eine Schaltfläche oder Eingabeaktion fordert einen Abbruch an.
* Ein Objekt mit Lebensdauer wird freigegeben.
* Ein benutzerdefiniertes Protokoll empfängt eine Abbruchnachricht.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Aufräum-Hook, der genau einmal nach der Anforderung aufgerufen wird.

**Anwendungsfälle**

* Trennen Sie das Quellsignal.
* Geben Sie einen Timer oder Worker frei.
* Löschen Sie Referenzen.

Rufen Sie ihn nicht direkt auf.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Vollständiges Beispiel: benutzerdefinierter Abbruch aus einer Methode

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

`MonitoredCustomTask` ist ein `CustomTask`, der Deadlocks an den Add-on-Monitor meldet. Verwenden Sie ihn, wenn ein Fehler den Task für immer ausstehend lassen könnte.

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

Wird regelmäßig aufgerufen, solange der Task ausstehend ist. Geben Sie nur dann `true` zurück, wenn kein zukünftiges Ereignis ihn beenden kann. Der Monitor ruft `release_cancel()` auf, nachdem `is_indefinitely_pending()` bei `godot_task/monitor/confirm_frames` aufeinanderfolgenden Prüfungen `true` zurückgegeben hat (Standard: `2`).

**Anwendungsfälle**

* Erkennen Sie einen freigegebenen Signalbesitzer.
* Erkennen Sie einen verlorenen Worker/eine verlorene Verbindung.
* Erkennen Sie einen unmöglichen Zustand in einer Zustandsmaschine.

Verwenden Sie es nicht als normale Timeout-Logik; verwenden Sie dafür `Cancel.timeout`.

## MonitoredCustomCancel

`MonitoredCustomCancel` ist ein `CustomCancel`, der Deadlocks meldet. Geben Sie in `is_indefinitely_pending()` `true` zurück, wenn die Abbruchquelle nicht mehr ausgelöst werden kann. Der Monitor ruft `request()` nach der konfigurierten Anzahl aufeinanderfolgender `true`-Ergebnisse auf (`godot_task/monitor/confirm_frames`, Standard: `2`).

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

## Checkliste für benutzerdefinierte Implementierungen

1. Rufen Sie `super(name)` in `_init` auf.
2. Schließen Sie genau einmal ab oder brechen Sie genau einmal ab.
3. Implementieren Sie `finalize()`.
4. Trennen Sie Signale, die Sie verbunden haben.
5. Verwenden Sie `get_cascade_cancel()` für einfache untergeordnete `Task`-Instanzen.
6. Verwenden Sie `temporary_wait` / `temporary_release` für untergeordnete `CustomTask`-Instanzen.
7. Leiten Sie von der überwachten Variante ab, wenn ein endloses Warten möglich ist, und lassen Sie `is_indefinitely_pending()` bei aufeinanderfolgenden Prüfungen `true` zurückgeben.
8. Fügen Sie Tests für Abschluss-, Abbruch- und Bereinigungspfade hinzu.
