[Zpět na index dokumentace](index.md)

<a id="custom-tasks-and-cancels"></a>

# Vlastní úlohy a zrušení

Vestavěné továrny pokrývají většinu případů. Když externí událost nebo zdroj
potřebuje vlastní typ, odvoďte z těchto tříd.

| Základ | Použijte, když |
| --- | --- |
| `CustomTask` | Potřebujete vlastní implementaci `Task`. |
| `CustomCancel` | Potřebujete vlastní zdroj zrušení. |
| `MonitoredCustomTask` | Vlastní úloha může uváznout a měla by být detekována. |
| `MonitoredCustomCancel` | Vlastní zrušení se může zaseknout a mělo by být detekováno. |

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

`CustomTask` implementuje evidenci `Task`. Poskytujete:

* ladicí název předaný konstruktoru;
* událost, která volá `release_complete(result)` nebo `release_cancel()`;
* úklid v `finalize()`.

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

### Pravidla

* Zavolejte `release_complete` nebo `release_cancel` **právě jednou**.
* `finalize()` se zavolá právě jednou poté, co úloha přejde do koncového stavu. Nevolejte ji
  sami.
* V `finalize()` odpojte signály a uvolněte zdroje.
* `CustomTask` začíná jako čekající. Nedokončí se, dokud ji neuvolníte.
* Pokud čekáte na jinou `CustomTask`, použijte `temporary_wait` / `temporary_release`.
* Pokud čekáte na obyčejnou `Task`, předejte `get_cascade_cancel()` jako zrušení.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Vrací název předaný do `super(name)`. Implementuje `Task.get_name`.

**Případy použití:** protokoly, popisky ladicího programu, testovací asertace.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Vrací stav spravovaný `CustomTask`.

**Případy použití:** diagnostika a protokolování, které potřebují přesný stav.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Vrací sdílené zrušení, které se vyžádá, když tato úloha přejde do koncového stavu, buď
dokončením, nebo zrušením.
Pokud je úloha již dokončena, vrácené zrušení je již vyžádáno.

**Případy použití**

* Předejte je podřízené `Task.wait(cancel)`, aby se podřízená úloha zastavila, když
  nadřazená přejde do koncového stavu.
* Zabraňte osiřelým čekáním v kombinátorech a vlastních úlohách.
* Zastavte práci na pozadí, když je stále potřeba jen výsledek nadřazené úlohy.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Vrácené zrušení nevyžadujte ručně.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Čeká, dokud se nezavolá `release_complete` nebo `release_cancel`. Požadavek na zrušení
zruší tuto úlohu prostřednictvím `release_cancel`.

**Případy použití:** volající čekají na vlastní úlohu stejně jako na vestavěnou úlohu.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Uloží výsledek, přejde do dokončeného stavu a probudí čekající.

**Případy použití**

* Dokončete, když externí operace uspěje.
* Zveřejněte konečnou hodnotu ruční pipeline.
* Vraťte hodnotu z vlastního přemostění událostí.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Přejde do zrušeného stavu a probudí čekající. `wait()` vrátí `null`.

**Případy použití**

* Označte externí operaci jako neúspěšnou.
* Přerušte, když požadovaný objekt zmizí.
* Implementujte vlastní časový limit nebo selhání ověření.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Čeká na jinou `CustomTask`, aniž by na ni zaregistroval zrušení volajícího.
Předejte `self` jako `object`.

**Případy použití**

* Skládejte vlastní úlohy, aniž byste narušili čekající vnitřní úlohy.
* Čekejte na sdílenou úlohu z více vlastních úloh.
* Uvolněte konkrétního čekajícího pomocí `temporary_release`.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Každé volání musí být spárováno s `temporary_release`, obvykle ve `finalize()`.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Uvolní čekání vytvořené pomocí `temporary_wait(object)`. Uvolnění, které proběhne
před `temporary_wait`, se zapamatuje, takže čekání se vrátí okamžitě.

**Případy použití**

* Zrušte závislost, aniž byste zrušili vnitřní úlohu.
* Proveďte úklid ve `finalize()`.
* Nechte úlohu přejít do koncového stavu, zatímco se její závislé úlohy zahazují.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Háček pro úklid volaný právě jednou, když úloha přejde do koncového stavu.

**Případy použití**

* Odpojte signály.
* Uvolněte pracovní uzly/časovače.
* Uvolněte reference `temporary_wait`.

Nevolejte jej přímo.

<a id="complete-example-signal-backed-custom-task"></a>

### Kompletní příklad: vlastní úloha založená na signálu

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

### Kompletní příklad: skládání vlastních úloh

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

`CustomCancel` implementuje evidenci `Cancel`. Poskytujete:

* ladicí název předaný konstruktoru;
* událost, která volá `request()`;
* úklid v `finalize()`.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Pravidla

* Zavolejte `request()`, když událost nastane. Pozdější volání se ignorují.
* `requested` se vyšle jednou.
* `finalize()` se zavolá právě jednou po požadavku. Nevolejte ji
  sami.
* V `finalize()` odpojte signály a uvolněte zdroje.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Vrací, zda bylo zrušení vyžádáno.

**Případy použití:** vyhněte se zahájení nové práce po zrušení, asertujte stav v testech,
zabezpečte úklid.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Vrací název předaný do `super(name)`.

**Případy použití:** protokoly, popisky ladicího programu, testovací asertace.

### CustomCancel.request

```gdscript
func request() -> void
```

Vyžádá zrušení, vyšle `requested` a jednou zavolá `finalize()`.

**Případy použití**

* Tlačítko nebo vstupní akce vyžádá zrušení.
* Objekt určující životnost se uvolní.
* Vlastní protokol obdrží zprávu o přerušení.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Háček pro úklid volaný právě jednou po požadavku.

**Případy použití**

* Odpojte zdrojový signál.
* Uvolněte časovač nebo pracovníka.
* Vymažte reference.

Nevolejte jej přímo.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Kompletní příklad: vlastní zrušení z metody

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

`MonitoredCustomTask` je `CustomTask`, která hlásí uváznutí monitoru
doplňku. Použijte ji, když by chyba mohla nechat úlohu navždy čekající.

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

Volá se pravidelně, dokud je úloha čekající. Vraťte `true` pouze tehdy, když ji žádná budoucí
událost nemůže přivést do koncového stavu. Monitor zavolá `release_cancel()` poté, co
`is_indefinitely_pending()` vrátí `true` při
`godot_task/monitor/confirm_frames` po sobě jdoucích kontrolách (výchozí `2`).

**Případy použití**

* Detekujte uvolněného vlastníka signálu.
* Detekujte ztraceného pracovníka/spojení.
* Detekujte nemožný stav ve stavovém automatu.

Nepoužívejte jej jako běžnou logiku časového limitu; k tomu použijte `Cancel.timeout`.

## MonitoredCustomCancel

`MonitoredCustomCancel` je `CustomCancel`, která hlásí uváznutí. Vraťte
`true` z `is_indefinitely_pending()`, když zdroj zrušení už nemůže
být aktivován. Monitor zavolá `request()` po nakonfigurovaném počtu po sobě jdoucích
výsledků `true` (`godot_task/monitor/confirm_frames`, výchozí `2`).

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

## Kontrolní seznam pro vlastní implementace

1. Zavolejte `super(name)` v `_init`.
2. Dokončete nebo zrušte právě jednou.
3. Implementujte `finalize()`.
4. Odpojte signály, které jste připojili.
5. Použijte `get_cascade_cancel()` pro podřízené instance `Task`.
6. Použijte `temporary_wait` / `temporary_release` pro podřízené `CustomTask`.
7. Pokud je možné čekat navždy, odvoďte se od monitorované varianty a nechte
   `is_indefinitely_pending()` vracet `true` při po sobě jdoucích kontrolách.
8. Přidejte testy pro cesty dokončení, zrušení a úklidu.
