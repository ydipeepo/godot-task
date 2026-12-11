# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task ist ein GDScript-Add-on für pseudo-asynchrone Programmierung. Es wandelt Signale, Coroutinen, Timer, Ressourcenladevorgänge und HTTP-Anfragen in awaitbare `Task`-Werte um, mit kooperativem Abbruch über `Cancel`.

```gdscript
# Wait for a signal and read its arguments.
var args: Variant = await Task.from_signal_name(self, &"completed").wait()

# Run work in parallel and collect the results in input order.
var results: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_method_name(self, &"load_data"),
	Task.http_get("https://example.com/data.json"),
])
```

Erfordert **Godot 4.8** oder höher.

## Installation

1. Kopiere `addons/godot-task` in das Verzeichnis `addons/` deines Projekts.
2. Aktiviere **Godot Task** unter **Projekt > Projekteinstellungen > Plugins**.
3. Das Plugin registriert das Singleton `_TaskAutoload` automatisch.

## Dokumentation

| Dokument | Inhalt |
| --- | --- |
| [Dokumentationsindex](docs/de/index.md) | Überblick und Dokumentationsübersicht |
| [Konzepte](docs/de/concepts.md) | Task-Zustände, Abbruch, INIT-Normalisierung, Überwachung |
| [Task-Referenz](docs/de/reference-task.md) | Jede `Task`-Methode, Signatur, Verhalten und Anwendungsfälle |
| [Cancel-Referenz](docs/de/reference-cancel.md) | Jede `Cancel`-Methode und Anwendungsfälle |
| [Benutzerdefinierte Tasks und Cancels](docs/de/reference-custom.md) | `CustomTask`, `CustomCancel`, überwachte Varianten |
| [Rezepte](docs/de/recipes.md) | Kopierfertige Muster für häufige Situationen |

## Auf einen Blick

```gdscript
# Completed / canceled / pending forever.
var a := Task.completed(123)
var b := Task.canceled()
var c := Task.never()

# Wrap methods, signals and dynamic values.
var d := Task.from_method_name(self, &"do_work")
var e := Task.from_signal_name(self, &"finished")
var f := Task.from(self, &"do_work", [1, 2])

# Compose.
var all := Task.all(a, d, 7)
var first := Task.any(d, e)
var settled := Task.all_settled(a, b)

# Cancel a wait.
var result: Variant = await Task.delay(10.0).wait(Cancel.timeout(1.0))
```

## Lizenz

Alle Inhalte dieses Projekts stehen unter der beigefügten 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE)-Lizenz.

### Namensnennung

Eine Namensnennung ist nicht erforderlich, wird aber geschätzt. Wenn du eine Nennung vornehmen möchtest, nenne bitte „Ydi“.
