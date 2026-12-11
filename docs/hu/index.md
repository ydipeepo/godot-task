[Vissza a README-hez](../../README.hu.md)

<a id="godot-task-documentation"></a>

# Godot Task dokumentáció

A Godot Task egy GDScript-bővítmény, amely egyetlen awaitelhető absztrakciót biztosít szignálokhoz, korutinokhoz, időzítőkhöz, erőforrás-betöltésekhez és HTTP-kérésekhez. Pszeudoaszinkron kódhoz készült, ahol a visszahívások egyébként egymásba ágyazódnának.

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

## Dokumentációtérkép

| Dokumentum | Akkor olvasd, amikor... |
| --- | --- |
| [Alapfogalmak](concepts.md) | Meg szeretnéd érteni az állapotokat, a megszakítást, az INIT-értékeket és a monitorozást |
| [Task-referencia](reference-task.md) | Ki kell keresned egy `Task` metódust, annak eredményét és használati eseteit |
| [Cancel-referencia](reference-cancel.md) | Ki kell keresned egy `Cancel` forrást vagy megszakítási mintát |
| [Egyedi Taskok és Cancelok](reference-custom.md) | Saját `Task` vagy `Cancel` implementációt készítesz |
| [Receptek](recipes.md) | Egy konkrét helyzethez szeretnél mintát másolni |

<a id="requirements-and-installation"></a>

## Követelmények és telepítés

* Godot **4.8** vagy újabb.
* Másold a `addons/godot-task` mappát a projektedbe.
* Engedélyezd a **Godot Task** bővítményt a **Project > Project Settings > Plugins** menüben.
* A bővítmény automatikusan hozzáadja a `_TaskAutoload` szingletont.

<a id="what-the-add-on-gives-you"></a>

## Mit nyújt a bővítmény

* `Task`: egy jövőben meghatározott érték **pending**, **completed** és **canceled** állapotokkal.
* `Cancel`: egy egyirányú megszakítási kérés, amely összeállítható, időzíthető és szignálargumentumok alapján szűrhető.
* `CustomTask` / `CustomCancel`: bővítési pontok külső eseményekhez.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: feladat- és megszakítás-alaposztályok egyedi implementációkhoz, amelyek holtpontot jelentenek.
* Kombinátorok: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Szabványos források: metódusok, kötött metódusok, szignálok, szűrt szignálok, késleltetések, képkockahatárok, erőforrás-betöltések és HTTP-kérések.

<a id="five-minute-tour"></a>

## Ötperces bemutató

<a id="await-a-value"></a>

### Várakozás egy értékre

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Várakozás szignálra

Az eredmény egy `Array`, amely a szignál argumentumait tartalmazza.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Várakozás metódusra vagy korutinra

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Várakozás megszakítása

Egy `Cancel` átadása megszakítja a várakozást **és** magát a feladatot is.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Feladatok összeállítása

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Projektbeállítások

A bővítmény a következő beállításokat definiálja a **Project > Project Settings** alatt:

| Beállítás | Alapértelmezés | Rendeltetés |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Holtpontfigyelés engedélyezése. |
| `godot_task/monitor/max_recursion` | `3` | A holtpont észlelése utáni utóellenőrzések maximális száma. A `0` letiltja az utóellenőrzéseket. |
| `godot_task/monitor/confirm_frames` | `2` | Egy feladat/megszakítás lezárásához szükséges egymást követő `true` eredmények száma. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | A hátralévő monitorozott objektumok megszakítása kilépéskor. |
| `godot_task/debug/suppress_error_message` | `false` | A bővítmény hibaüzeneteinek elnyomása. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Metódusszignatúrák ellenőrzése feladat létrehozásakor. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Szignálszűrők ellenőrzése megszakítás/feladat létrehozásakor. |

<a id="license"></a>

## Licenc

MIT. Lásd: [LICENSE](../../LICENSE).
