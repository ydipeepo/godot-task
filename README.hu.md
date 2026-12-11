# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

A Godot Task egy GDScript kiegészítő pszeudo-aszinkron programozáshoz. A jeleket, korutinokat, időzítőket, erőforrás-betöltéseket és HTTP-kéréseket awaitelhető `Task` értékekké alakítja, a `Cancel` segítségével megvalósított kooperatív megszakítással.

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

**Godot 4.8** vagy újabb verziót igényel.

## Telepítés

1. Másold az `addons/godot-task` mappát a projekted `addons/` könyvtárába.
2. Engedélyezd a **Godot Task** beépülő modult a **Project > Project Settings > Plugins** menüben.
3. A beépülő modul automatikusan regisztrálja a `_TaskAutoload` szingletont.

## Dokumentáció

| Dokumentum | Tartalom |
| --- | --- |
| [Dokumentációs index](docs/hu/index.md) | Áttekintés és dokumentációs térkép |
| [Fogalmak](docs/hu/concepts.md) | Task-állapotok, megszakítás, INIT-normalizálás, monitorozás |
| [Task-referencia](docs/hu/reference-task.md) | Minden `Task` metódus, szignatúra, viselkedés és használati eset |
| [Cancel-referencia](docs/hu/reference-cancel.md) | Minden `Cancel` metódus és használati eset |
| [Egyedi taszkok és megszakítások](docs/hu/reference-custom.md) | `CustomTask`, `CustomCancel`, monitorozott változatok |
| [Receptek](docs/hu/recipes.md) | Másolható minták gyakori helyzetekhez |

## Egy pillantásra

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

## Licenc

A projekt minden tartalma a mellékelt 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) licenc alatt érhető el.

### Szerzőség feltüntetése

A szerzőség feltüntetése nem kötelező, de nagyra értékeljük. Ha szeretnéd feltüntetni, kérjük, "Ydi" néven tedd.
