[Zpět na README](../../README.cs.md)

<a id="godot-task-documentation"></a>

# Dokumentace Godot Task

Godot Task je doplněk pro GDScript, který poskytuje jednotnou awaitovatelnou abstrakci pro
signály, korutiny, časovače, načítání zdrojů a HTTP požadavky. Je navržen pro
pseudoasynchronní kód, kde by jinak byla zpětná volání vnořená.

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

## Mapa dokumentace

| Dokument | Přečtěte si jej, když potřebujete... |
| --- | --- |
| [Koncepty](concepts.md) | Pochopit stavy, zrušení, hodnoty INIT a monitorování |
| [Reference Task](reference-task.md) | Vyhledat metodu `Task`, její výsledek a případy použití |
| [Reference Cancel](reference-cancel.md) | Vyhledat zdroj `Cancel` nebo idiom zrušení |
| [Vlastní tasky a cally](reference-custom.md) | Implementovat vlastní `Task` nebo `Cancel` |
| [Recepty](recipes.md) | Zkopírovat vzor pro konkrétní situaci |

<a id="requirements-and-installation"></a>

## Požadavky a instalace

* Godot **4.8** nebo novější.
* Zkopírujte `addons/godot-task` do svého projektu.
* Povolte **Godot Task** v **Projekt > Nastavení projektu > Zásuvné moduly**.
* Plugin automaticky přidá singleton `_TaskAutoload`.

<a id="what-the-add-on-gives-you"></a>

## Co vám doplněk nabízí

* `Task`: hodnota určená v budoucnosti se stavy **čekající**, **dokončený** a
  **zrušený**.
* `Cancel`: jednosměrný požadavek na zrušení, který lze skládat, časovat a
  filtrovat podle argumentů signálu.
* `CustomTask` / `CustomCancel`: rozšiřující body pro externí události.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: základní třídy úloh a
  zrušení pro vlastní implementace, které hlásí uváznutí.
* Kombinátory: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Standardní zdroje: metody, svázané metody, signály, filtrované signály, zpoždění,
  hranice snímků, načítání zdrojů a HTTP požadavky.

<a id="five-minute-tour"></a>

## Pětiminutová prohlídka

<a id="await-a-value"></a>

### Čekání na hodnotu

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Čekání na signál

Výsledkem je `Array` obsahující argumenty signálu.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Čekání na metodu nebo korutinu

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Zrušení čekání

Předání `Cancel` zruší čekání **a** také samotný task.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Skládání tasků

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Nastavení projektu

Plugin definuje tato nastavení v **Projekt > Nastavení projektu**:

| Nastavení | Výchozí | Účel |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Povolit monitorování uváznutí. |
| `godot_task/monitor/max_recursion` | `3` | Maximální počet následných patrol po detekci uváznutí. `0` následné patroly vypne. |
| `godot_task/monitor/confirm_frames` | `2` | Počet po sobě jdoucích výsledků `true` potřebných k tomu, než je task/cancel usazen. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Zrušit zbývající monitorované objekty při ukončení. |
| `godot_task/debug/suppress_error_message` | `false` | Potlačit chybové zprávy doplňku. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Validovat signatury metod při vytvoření tasku. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Validovat filtry signálů při vytvoření cancel/tasku. |

<a id="license"></a>

## Licence

MIT. Viz [LICENSE](../../LICENSE).
