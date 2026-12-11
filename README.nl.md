# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task is een GDScript-add-on voor pseudo-asynchrone programmering. Het
zet signalen, coroutines, timers, het laden van resources en HTTP-verzoeken om
in awaitbare `Task`-waarden, met coöperatieve annulering via `Cancel`.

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

Vereist **Godot 4.8** of later.

## Installatie

1. Kopieer `addons/godot-task` naar de map `addons/` van je project.
2. Schakel **Godot Task** in via **Project > Project Settings > Plugins**.
3. De plug-in registreert automatisch de singleton `_TaskAutoload`.

## Documentatie

| Document | Inhoud |
| --- | --- |
| [Documentatie-index](docs/nl/index.md) | Overzicht en documentatiekaart |
| [Concepten](docs/nl/concepts.md) | Task-statussen, annulering, INIT-normalisatie, monitoring |
| [Task-referentie](docs/nl/reference-task.md) | Elke `Task`-methode, signatuur, gedrag en gebruiksscenario's |
| [Cancel-referentie](docs/nl/reference-cancel.md) | Elke `Cancel`-methode en gebruiksscenario's |
| [Aangepaste taken en cancels](docs/nl/reference-custom.md) | `CustomTask`, `CustomCancel`, gemonitorde varianten |
| [Recepten](docs/nl/recipes.md) | Kopieer-en-plakpatronen voor veelvoorkomende situaties |

## In één oogopslag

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

## Licentie

Alle inhoud van dit project valt onder de bijgevoegde 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE)-licentie.

### Naamsvermelding

Naamsvermelding is niet vereist, maar wordt gewaardeerd. Als je een naamsvermelding wilt opnemen, vermeld dan "Ydi".
