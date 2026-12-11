[Vissza a dokumentáció indexéhez](index.md)

<a id="custom-tasks-and-cancels"></a>

# Egyedi feladatok és megszakítások

A beépített gyárak a legtöbb esetet lefedik. Ha egy külső esemény vagy erőforrás saját típust igényel, származtass ezekből az osztályokból.

| Alap | Akkor használd, ha |
| --- | --- |
| `CustomTask` | Egyedi `Task`-implementációra van szükséged. |
| `CustomCancel` | Egyedi megszakítási forrásra van szükséged. |
| `MonitoredCustomTask` | Egy egyedi feladat holtpontra juthat, és ezt fel kell ismerni. |
| `MonitoredCustomCancel` | Egy egyedi megszakítás elakadhat, és ezt fel kell ismerni. |

## CustomTask

```mermaid
flowchart LR
    Pending["STATE_PENDING"] -->|"wait()"| Waiting["STATE_PENDING_WITH_WAITERS"]
    Pending -->|"release_complete(result)"| Completed["STATE_COMPLETED"]
    Waiting -->|"release_complete(result)"| Completed
    Pending -->|"release_cancel()"| Canceled["STATE_CANCELED"]
    Waiting -->|"release_cancel()"| Canceled
    Completed -->|"finalize() once"| Done["settled"]
    Canceled -->|"finalize() once"| Done
```

A `CustomTask` valósítja meg a `Task` nyilvántartását. A következőket kell megadnod:

* egy hibakeresési nevet, amelyet a konstruktornak adsz át;
* azt az eseményt, amely meghívja a `release_complete(result)` vagy `release_cancel()` metódust;
* a `finalize()` tisztítási műveletet.

```gdscript
class MyTask extends CustomTask:

	func _init() -> void:
		super(&"MyTask")
		release_complete.call_deferred(123)

	func finalize() -> void:
		pass
```

```gdscript
var value: Variant = await MyTask.new().wait()
```

<a id="rules"></a>

### Szabályok

* A `release_complete` vagy `release_cancel` metódust **pontosan egyszer** hívd meg.
* A `finalize()` pontosan egyszer hívódik meg, miután a feladat lezárult. Ne hívd meg te magad.
* A `finalize()`-ben válaszd le a szignálokat, és szabadítsd fel az erőforrásokat.
* A `CustomTask` függőben lévőként indul. Nem fejeződik be, amíg fel nem oldod.
* Ha egy másik `CustomTask`-re vársz, használd a `temporary_wait` / `temporary_release` metódusokat.
* Ha egy egyszerű `Task`-re vársz, add át a `get_cascade_cancel()` hívást `cancel` paraméterként.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Visszaadja a `super(name)` metódusnak átadott nevet. A `Task.get_name` implementációja.

**Használati esetek:** naplók, hibakeresői címkék, teszt-állítások.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Visszaadja a `CustomTask` által karbantartott állapotot.

**Használati esetek:** diagnosztika és naplózás, amelyeknek a pontos állapotra van szükségük.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Egy megosztott megszakítást ad vissza, amelyet akkor kérünk, amikor ez a feladat lezárul – akár befejezéssel, akár megszakítással.
Ha a feladat már lezárult, a visszaadott megszakítás már kérve van.

**Használati esetek**

* Add át egy gyermek `Task.wait(cancel)` hívásnak, hogy a gyermek leálljon, amikor a szülő lezárul.
* Akadályozd meg az árva várakozásokat a kombinátorokban és az egyedi feladatokban.
* Állítsd le a háttérmunkát, amikor már csak a szülő eredményére van szükség.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Ne kérj manuálisan megszakítást a visszaadott objektumon.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Addig vár, amíg a `release_complete` vagy a `release_cancel` meg nem hívódik. Egy megszakításkérés a `release_cancel`-en keresztül megszakítja ezt a feladatot.

**Használati esetek:** a hívók pontosan úgy várnak egy egyedi feladatra, mint egy beépített feladatra.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Eltárolja az eredményt, átlép a befejezett állapotba, és felébreszti a várakozókat.

**Használati esetek**

* Fejezd be, amikor egy külső művelet sikeres.
* Tedd közzé egy manuális folyamat végső értékét.
* Adj vissza egy értéket egy egyedi eseményhídból.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Átlép a megszakított állapotba, és felébreszti a várakozókat. A `wait()` `null`-t ad vissza.

**Használati esetek**

* Jelölj sikertelennek egy külső műveletet.
* Szakíts meg, amikor egy szükséges objektum eltűnik.
* Valósíts meg egyedi időtúllépést vagy validációs hibát.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Egy másik `CustomTask`-re vár anélkül, hogy regisztrálná rajta a hívó megszakítását. Add át a `self`-et `object`-ként.

**Használati esetek**

* Készíts összetett egyedi feladatokat anélkül, hogy zavarnád a belső feladat várakozóit.
* Várj egy megosztott feladatra több egyedi feladatból.
* Oldj fel egy adott várakozót a `temporary_release` segítségével.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Minden hívást párosítani kell egy `temporary_release` hívással, általában a `finalize()`-ben.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Felszabadítja a `temporary_wait(object)` által létrehozott várakozást. A `temporary_wait` előtt történő felszabadítás emlékezve marad, így a várakozás azonnal visszatér.

**Használati esetek**

* Szakíts meg egy függőséget anélkül, hogy megszakítanád a belső feladatot.
* Tisztíts a `finalize()`-ben.
* Hagyd, hogy a feladat lezáruljon, miközben a függőit eldobják.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Tisztítási hook, amely pontosan egyszer hívódik meg, amikor a feladat lezárul.

**Használati esetek**

* Szignálok leválasztása.
* Worker csomópontok/időzítők felszabadítása.
* A `temporary_wait` hivatkozásainak felszabadítása.

Ne hívd meg közvetlenül.

<a id="complete-example-signal-backed-custom-task"></a>

### Teljes példa: szignál-alapú egyedi feladat

```gdscript
class SignalTask extends CustomTask:

	var _object: Object
	var _signal_name: StringName

	func _init(object: Object, signal_name: StringName) -> void:
		super(&"SignalTask")
		_object = object
		_signal_name = signal_name
		_object.connect(_signal_name, _on_signal)

	func _on_signal(...args: Array) -> void:
		release_complete(args)

	func finalize() -> void:
		if is_instance_valid(_object) and _object.is_connected(_signal_name, _on_signal):
			_object.disconnect(_signal_name, _on_signal)
		_object = null
```

<a id="complete-example-composing-custom-tasks"></a>

### Teljes példa: egyedi feladatok összeállítása

```gdscript
class ChainTask extends CustomTask:

	var _dependency: CustomTask

	func _init(dependency: CustomTask) -> void:
		super(&"ChainTask")
		_dependency = dependency
		_fork()

	func _fork() -> void:
		var result: Variant = await _dependency.temporary_wait(self)
		if not is_pending():
			return
		if _dependency.is_completed():
			release_complete(result)
		else:
			release_cancel()

	func finalize() -> void:
		_dependency.temporary_release(self)
		_dependency = null
```

## CustomCancel

```mermaid
flowchart LR
    Pending["pending"] -->|"request()"| Requested["requested"]
    Requested -->|"finalize() once"| Done["settled"]
```

A `CustomCancel` valósítja meg a `Cancel` nyilvántartását. A következőket kell megadnod:

* egy hibakeresési nevet, amelyet a konstruktornak adsz át;
* azt az eseményt, amely meghívja a `request()` metódust;
* a `finalize()` tisztítási műveletet.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Szabályok

* Hívd meg a `request()` metódust, amikor az esemény bekövetkezik. A későbbi hívások figyelmen kívül maradnak.
* A `requested` egyszer kerül kibocsátásra.
* A `finalize()` pontosan egyszer hívódik meg a kérés után. Ne hívd meg te magad.
* A `finalize()`-ben válaszd le a szignálokat, és szabadítsd fel az erőforrásokat.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Visszaadja, hogy történt-e megszakításkérés.

**Használati esetek:** új munka indításának elkerülése megszakítás után, állapot ellenőrzése tesztekben, tisztítás védelme.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Visszaadja a `super(name)` metódusnak átadott nevet.

**Használati esetek:** naplók, hibakeresői címkék, teszt-állítások.

### CustomCancel.request

```gdscript
func request() -> void
```

Megszakítást kér, kibocsátja a `requested` szignált, és egyszer meghívja a `finalize()` metódust.

**Használati esetek**

* Egy gomb vagy bemeneti művelet megszakítást kér.
* Egy élettartam-objektum felszabadul.
* Egy egyedi protokoll megszakítási üzenetet kap.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Tisztítási hook, amely pontosan egyszer hívódik meg a kérés után.

**Használati esetek**

* A forrásszignál leválasztása.
* Egy időzítő vagy worker felszabadítása.
* Hivatkozások törlése.

Ne hívd meg közvetlenül.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Teljes példa: egyedi megszakítás metódusból

```gdscript
class MethodCancel extends CustomCancel:

	var _callback: Callable

	func _init(callback: Callable) -> void:
		super(&"MethodCancel")
		_callback = callback

	func request() -> void:
		_callback.call()
		super.request()

	func finalize() -> void:
		_callback = Callable()
```

## MonitoredCustomTask

A `MonitoredCustomTask` egy olyan `CustomTask`, amely holtpontokat jelent a bővítmény monitorának. Akkor használd, amikor egy hiba miatt a feladat örökre függőben maradhat.

```gdscript
class GuardedTask extends MonitoredCustomTask:

	func _init(source: Object) -> void:
		super(&"GuardedTask")
		_source = source

	func is_indefinitely_pending() -> bool:
		return not is_instance_valid(_source)

	func finalize() -> void:
		_source = null

	var _source: Object
```

### MonitoredCustomTask.is_indefinitely_pending

```gdscript
func is_indefinitely_pending() -> bool
```

Rendszeresen hívódik, amíg a feladat függőben van. Csak akkor adj vissza `true`-t, ha semmilyen jövőbeli esemény nem tudja lezárni. A monitor akkor hívja meg a `release_cancel()` metódust, miután az `is_indefinitely_pending()` `true`-t adott vissza `godot_task/monitor/confirm_frames` egymást követő ellenőrzésen (alapértelmezés: `2`).

**Használati esetek**

* Egy felszabadított szignáltulajdonos felismerése.
* Egy elveszett worker/kapcsolat felismerése.
* Egy lehetetlen állapot felismerése egy állapotgépben.

Ne használd normál időtúllépési logikaként; arra a `Cancel.timeout` való.

## MonitoredCustomCancel

A `MonitoredCustomCancel` egy olyan `CustomCancel`, amely holtpontokat jelent. Adj vissza `true`-t az `is_indefinitely_pending()` metódusból, amikor a megszakítási forrás már nem tud jelet adni. A monitor a beállított számú egymást követő `true` eredmény után hívja meg a `request()` metódust (`godot_task/monitor/confirm_frames`, alapértelmezés: `2`).

```gdscript
class GuardedCancel extends MonitoredCustomCancel:

	func _init(source: Object) -> void:
		super(&"GuardedCancel")
		_source = source

	func is_indefinitely_pending() -> bool:
		return not is_instance_valid(_source)

	func finalize() -> void:
		_source = null

	var _source: Object
```

<a id="checklist-for-custom-implementations"></a>

## Ellenőrzőlista egyedi implementációkhoz

1. Hívd meg a `super(name)` metódust az `_init`-ben.
2. Fejezd be vagy szakítsd meg pontosan egyszer.
3. Valósítsd meg a `finalize()` metódust.
4. Válaszd le az általad csatlakoztatott szignálokat.
5. Használd a `get_cascade_cancel()` metódust egyszerű `Task` gyermekekhez.
6. Használd a `temporary_wait` / `temporary_release` metódusokat `CustomTask` gyermekekhez.
7. Származtass a monitorozott változatból, ha lehetséges az örökös várakozás, és az egymást követő ellenőrzések során tartsd `true` értéken az `is_indefinitely_pending()` metódust.
8. Írj teszteket a befejezési, megszakítási és tisztítási útvonalakhoz.
