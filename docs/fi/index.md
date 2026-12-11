[Takaisin README-tiedostoon](../../README.fi.md)

<a id="godot-task-documentation"></a>

# Godot Task -dokumentaatio

Godot Task on GDScript-lisäosa, joka tarjoaa yhden odotettavan abstraktion signaaleille, korutiineille, ajastimille, resurssien latauksille ja HTTP-pyynnöille. Se on suunniteltu näennäisasynkroniseen koodiin, jossa takaisinkutsut olisivat muuten sisäkkäisiä.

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

## Dokumentaatiokartta

| Dokumentti | Lue se, kun tarvitset... |
| --- | --- |
| [Concepts](concepts.md) | Ymmärrä tilat, peruutus, INIT-arvot ja valvonta |
| [Task reference](reference-task.md) | Etsi `Task`-metodi, sen tulos ja käyttötapaukset |
| [Cancel reference](reference-cancel.md) | Etsi `Cancel`-lähde tai peruutusidiomi |
| [Custom tasks and cancels](reference-custom.md) | Toteuta oma `Task` tai `Cancel` |
| [Recipes](recipes.md) | Kopioi kaava konkreettiseen tilanteeseen |

<a id="requirements-and-installation"></a>

## Vaatimukset ja asennus

* Godot **4.8** tai uudempi.
* Kopioi `addons/godot-task` projektiisi.
* Ota **Godot Task** käyttöön kohdassa **Project > Project Settings > Plugins**.
* Lisäosa lisää `_TaskAutoload`-singletonin automaattisesti.

<a id="what-the-add-on-gives-you"></a>

## Mitä lisäosa tarjoaa

* `Task`: tulevaisuudessa määräytyvä arvo, jonka tilat ovat **pending**, **completed** ja **canceled**.
* `Cancel`: yksisuuntainen peruutuspyyntö, joka voidaan koostaa, ajastaa ja suodattaa signaaliargumenteilla.
* `CustomTask` / `CustomCancel`: laajennuspisteet ulkoisille tapahtumille.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: tehtävä- ja peruutusperusluokat mukautetuille toteutuksille, jotka raportoivat umpikujista.
* Kombinaattorit: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Vakiölähteet: metodit, sidotut metodit, signaalit, suodatetut signaalit, viiveet, kehysrajat, resurssien lataukset ja HTTP-pyynnöt.

<a id="five-minute-tour"></a>

## Viiden minuutin kierros

<a id="await-a-value"></a>

### Odota arvoa

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Odota signaalia

Tulos on `Array`, joka sisältää signaalin argumentit.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Odota metodia tai korutiinia

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Peruuta odotus

`Cancel`-olion välittäminen peruuttaa odotuksen **ja** itse tehtävän.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Koosta tehtäviä

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Projektiasetukset

Lisäosa määrittää nämä asetukset kohdassa **Project > Project Settings**:

| Asetus | Oletus | Tarkoitus |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Ota umpikujan valvonta käyttöön. |
| `godot_task/monitor/max_recursion` | `3` | Umpikujan havaitsemisen jälkeisten jälkitarkistuskierrosten enimmäismäärä. `0` poistaa jälkitarkistukset käytöstä. |
| `godot_task/monitor/confirm_frames` | `2` | Peräkkäiset `true`-tulokset, jotka vaaditaan ennen kuin tehtävä/peruutus vahvistetaan. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Peruuta jäljellä olevat valvotut objektit poistuttaessa. |
| `godot_task/debug/suppress_error_message` | `false` | Vaienna lisäosan virheilmoitukset. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Validoi metodien allekirjoitukset, kun tehtävä luodaan. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Validoi signaalien suodattimet, kun peruutus/tehtävä luodaan. |

<a id="license"></a>

## Lisenssi

MIT. Katso [LICENSE](../../LICENSE).
