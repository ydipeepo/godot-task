# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task to dodatek do GDScript do programowania pseudoasynchronicznego. Zamienia sygnały, korutyny, timery, ładowanie zasobów i żądania HTTP w wartości `Task`, na które można czekać, z kooperacyjnym anulowaniem przez `Cancel`.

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

Wymaga **Godot 4.8** lub nowszej wersji.

## Instalacja

1. Skopiuj `addons/godot-task` do katalogu `addons/` w swoim projekcie.
2. Włącz **Godot Task** w **Projekt > Ustawienia projektu > Wtyczki**.
3. Wtyczka automatycznie rejestruje singleton `_TaskAutoload`.

## Dokumentacja

| Dokument | Zawartość |
| --- | --- |
| [Indeks dokumentacji](docs/pl/index.md) | Przegląd i mapa dokumentacji |
| [Koncepcje](docs/pl/concepts.md) | Stany zadania, anulowanie, normalizacja INIT, monitorowanie |
| [Dokumentacja `Task`](docs/pl/reference-task.md) | Każda metoda `Task`, sygnatura, zachowanie i przypadki użycia |
| [Dokumentacja `Cancel`](docs/pl/reference-cancel.md) | Każda metoda `Cancel` i przypadki użycia |
| [Niestandardowe zadania i anulowania](docs/pl/reference-custom.md) | `CustomTask`, `CustomCancel`, warianty monitorowane |
| [Przepisy](docs/pl/recipes.md) | Gotowe do skopiowania wzorce dla typowych sytuacji |

## W skrócie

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

## Licencja

Cała zawartość tego projektu jest udostępniana na warunkach dołączonej licencji 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE).

### Atrybucja

Atrybucja nie jest wymagana, ale mile widziana. Jeśli chcesz podać autora, wskaż „Ydi”.
