[Zurück zur README](../../README.de.md)

<a id="godot-task-documentation"></a>

# Godot-Task-Dokumentation

Godot Task ist ein GDScript-Add-on, das eine einzige awaitbare Abstraktion für
Signale, Coroutinen, Timer, Ressourcenladevorgänge und HTTP-Anfragen bereitstellt.
Es ist für pseudo-asynchronen Code konzipiert, bei dem Rückrufe andernfalls
verschachtelt wären.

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

## Dokumentationsübersicht

| Dokument | Lesen Sie es, wenn Sie ... |
| --- | --- |
| [Konzepte](concepts.md) | Zustände, Abbruch, INIT-Werte und Überwachung verstehen möchten |
| [Task-Referenz](reference-task.md) | eine `Task`-Methode, ihr Ergebnis und Anwendungsfälle nachschlagen möchten |
| [Cancel-Referenz](reference-cancel.md) | eine `Cancel`-Quelle oder ein Abbruch-Idiom nachschlagen möchten |
| [Benutzerdefinierte Tasks und Cancels](reference-custom.md) | eigenen `Task` oder `Cancel` implementieren möchten |
| [Rezepte](recipes.md) | ein Muster für eine konkrete Situation kopieren möchten |

<a id="requirements-and-installation"></a>

## Voraussetzungen und Installation

* Godot **4.8** oder höher.
* Kopieren Sie `addons/godot-task` in Ihr Projekt.
* Aktivieren Sie **Godot Task** unter **Projekt > Projekteinstellungen > Plugins**.
* Das Plugin fügt das Singleton `_TaskAutoload` automatisch hinzu.

<a id="what-the-add-on-gives-you"></a>

## Was das Add-on bietet

* `Task`: ein erst zukünftig bestimmter Wert mit den Zuständen **pending**,
  **completed** und **canceled**.
* `Cancel`: eine einseitige Abbruchanforderung, die zusammengesetzt, zeitlich
  gesteuert und anhand von Signalargumenten gefiltert werden kann.
* `CustomTask` / `CustomCancel`: Erweiterungspunkte für externe Ereignisse.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: Basisklassen für Tasks und
  Cancels für benutzerdefinierte Implementierungen, die Deadlocks melden.
* Kombinatoren: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Standardquellen: Methoden, gebundene Methoden, Signale, gefilterte Signale,
  Verzögerungen, Frame-Grenzen, Ressourcenladevorgänge und HTTP-Anfragen.

<a id="five-minute-tour"></a>

## Fünf-Minuten-Tour

<a id="await-a-value"></a>

### Auf einen Wert warten

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Auf ein Signal warten

Das Ergebnis ist ein `Array`, das die Signalargumente enthält.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Auf eine Methode oder Coroutine warten

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Eine Warteoperation abbrechen

Das Übergeben eines `Cancel` bricht die Warteoperation **und** den Task selbst ab.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Tasks zusammensetzen

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Projekteinstellungen

Das Plugin definiert die folgenden Einstellungen unter **Projekt > Projekteinstellungen**:

| Einstellung | Standard | Zweck |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Deadlock-Überwachung aktivieren. |
| `godot_task/monitor/max_recursion` | `3` | Maximale Anzahl von Folgeprüfungen, nachdem ein Deadlock erkannt wurde. `0` deaktiviert Folgeprüfungen. |
| `godot_task/monitor/confirm_frames` | `2` | Anzahl aufeinanderfolgender `true`-Ergebnisse, die erforderlich ist, bevor ein Task/Cancel als abgeschlossen gilt. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Verbleibende überwachte Objekte beim Beenden abbrechen. |
| `godot_task/debug/suppress_error_message` | `false` | Fehlermeldungen des Add-ons unterdrücken. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Methodensignaturen beim Erstellen eines Tasks validieren. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Signalfilter beim Erstellen eines Cancels/Tasks validieren. |

<a id="license"></a>

## Lizenz

MIT. Siehe [LICENSE](../../LICENSE).
