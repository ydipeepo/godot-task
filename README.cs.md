# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task je doplněk pro GDScript pro pseudo-asynchronní programování. Převádí
signály, korutiny, časovače, načítání zdrojů a HTTP požadavky na hodnoty `Task`,
na které lze čekat, s kooperativním zrušením prostřednictvím `Cancel`.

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

Vyžaduje **Godot 4.8** nebo novější.

## Instalace

1. Zkopírujte `addons/godot-task` do adresáře `addons/` ve vašem projektu.
2. Povolte **Godot Task** v **Project > Project Settings > Plugins**.
3. Plugin automaticky zaregistruje singleton `_TaskAutoload`.

## Dokumentace

| Dokument | Obsah |
| --- | --- |
| [Index dokumentace](docs/cs/index.md) | Přehled a mapa dokumentace |
| [Koncepty](docs/cs/concepts.md) | Stavy `Task`, zrušení, normalizace INIT, monitorování |
| [Reference `Task`](docs/cs/reference-task.md) | Každá metoda `Task`, signatura, chování a případy použití |
| [Reference `Cancel`](docs/cs/reference-cancel.md) | Každá metoda `Cancel` a případy použití |
| [Vlastní úlohy a zrušení](docs/cs/reference-custom.md) | `CustomTask`, `CustomCancel`, monitorované varianty |
| [Recepty](docs/cs/recipes.md) | Vzory pro kopírování a vkládání pro běžné situace |

## Rychlý přehled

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

## Licence

Veškerý obsah tohoto projektu je licencován pod přiloženou licencí 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE).

### Uvedení autorství

Uvedení autorství není vyžadováno, ale je vítáno. Pokud chcete uvést autora, uveďte prosím „Ydi“.
