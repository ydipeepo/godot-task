# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task on GDScript-lisäosa näennäisasynkroniseen ohjelmointiin. Se muuttaa
signaalit, korutiinit, ajastimet, resurssien lataukset ja HTTP-pyynnöt
odotettaviksi `Task`-arvoiksi, ja yhteistoiminnallinen peruutus tapahtuu
`Cancel`-olion kautta.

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

Vaatii **Godot 4.8** tai uudemman.

## Asennus

1. Kopioi `addons/godot-task` projektisi `addons/`-hakemistoon.
2. Ota **Godot Task** käyttöön kohdassa **Project > Project Settings > Plugins**.
3. Lisäosa rekisteröi `_TaskAutoload`-singletonin automaattisesti.

## Dokumentaatio

| Asiakirja | Sisältö |
| --- | --- |
| [Dokumentaation hakemisto](docs/fi/index.md) | Yleiskatsaus ja dokumentaatiokartta |
| [Käsitteet](docs/fi/concepts.md) | Tehtävien tilat, peruutus, INIT-normalisointi, seuranta |
| [Task-viite](docs/fi/reference-task.md) | Jokainen `Task`-metodi, allekirjoitus, toiminta ja käyttötapaukset |
| [Cancel-viite](docs/fi/reference-cancel.md) | Jokainen `Cancel`-metodi ja käyttötapaukset |
| [Mukautetut tehtävät ja peruutukset](docs/fi/reference-custom.md) | `CustomTask`, `CustomCancel`, seuratut muunnelmat |
| [Reseptit](docs/fi/recipes.md) | Kopioi ja liitä -mallit yleisiin tilanteisiin |

## Yhdellä silmäyksellä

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

## Lisenssi

Kaikki tämän projektin sisältö on lisensoitu oheisen 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) -lisenssin mukaisesti.

### Nimeäminen

Nimeäminen ei ole pakollista, mutta se on arvostettua. Jos haluat antaa kunnian, nimeä tekijäksi "Ydi".
