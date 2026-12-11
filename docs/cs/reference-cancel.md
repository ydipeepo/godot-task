[Zpět na index dokumentace](index.md)

<a id="cancel-reference"></a>

# Referenční příručka Cancel

`Cancel` je jednosměrný požadavek na zrušení. Začíná jako nepožadovaný, jednou se stane požadovaným a nikdy se nevrátí do nepožadovaného stavu.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

Sémantiku zrušení najdete v [Konceptech](concepts.md#cancellation).

<a id="members"></a>

## Členy

### Cancel.SKIP

Zástupná hodnota pro filtrované argumenty signálu.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Vysílá se přesně jednou, když je požadováno zrušení. Pokud požadavek už mohl nastat, upřednostněte `is_requested()`.

**Případy použití**

* Ihned spusťte úklid, když se zdroj zrušení aktivuje.
* Aktualizujte UI (povolte/zakažte tlačítko).
* Propojte `Cancel` s jiným systémem.

<a id="method-index"></a>

## Přehled metod

| Metoda | Vrací | Typické použití |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Zdroj, u kterého už bylo požadováno zrušení. |
| [with_operators](#cancelwith_operators) | `Array` | Ruční/externí zrušení. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Zruší při vyslání pojmenovaného signálu. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Zruší při vyslání `Signal`. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Zruší při odpovídajícím vyslání. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Totéž, s filtrem v poli. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Filtrovaná varianta pro `Signal`. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Totéž, s filtrem v poli. |
| [from](#cancelfrom) | `Cancel` | Normalizuje dynamickou hodnotu INIT. |
| [from_v](#cancelfrom_v) | `Cancel` | Totéž, s polem INIT. |
| [timeout](#canceltimeout) | `Cancel` | Časový limit. |
| [deferred](#canceldeferred) | `Cancel` | Zruší na konci aktuálního snímku. |
| [merged](#cancelmerged) | `Cancel` | Spojí zdroje zrušení. |
| [merged_v](#cancelmerged_v) | `Cancel` | Totéž, s polem. |
| [is_requested](#cancelis_requested) | `bool` | Přečte stav zrušení. |
| [get_name](#cancelget_name) | `StringName` | Ladicí název. |

<a id="creation"></a>

## Vytváření

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Vytvoří již požadované zrušení.

**Případy použití**

* Představuje okamžité přerušení.
* Umožňuje zkrátit metodu, která vrací `Cancel`.
* Testujte cesty zrušení.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Vrací `[cancel, request: Callable]`.

**Případy použití**

* Přemostěte událost, která není signálem (volání metody, akce v UI).
* Umožněte nástroji editoru ručně požádat o zrušení.
* Vytvořte vlastní zrušení bez třídy.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Zavolejte `request` jednou. Pozdější volání jsou ignorována.

<a id="signal-sources"></a>

## Zdroje signálů

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Požádá o zrušení, když se pojmenovaný signál vysílá.

**Případy použití**

* Zrušte úlohu, když uzel opustí strom nebo se zavře dialog.
* Použijte existující signál `completed` (výchozí název).
* Svažte dlouhotrvající čekání se signálem životnosti.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Požádá o zrušení, když se `Signal` vysílá.

**Případy použití**

* Volající už má objekt signálu.
* Předávejte signál přes obecné API.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Požádá o zrušení při odpovídajícím vyslání signálu.

**Případy použití**

* Zrušte pouze tehdy, když je odebrána konkrétní položka.
* Ignorujte nesouvisející změny stavu.
* Filtrujte podle id a pro zbytek použijte `Cancel.SKIP`.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Varianta bez varargů pro pole filtrů.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Filtrovaná varianta, která přijímá hodnotu `Signal`.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Varianta bez varargů pro pole filtrů.

<a id="normalization"></a>

## Normalizace

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Normalizuje dynamickou hodnotu INIT na zrušení. Viz
[tabulka INIT pro Cancel](concepts.md#init-normalization).

**Případy použití**

* Vytvořte obecné API pro zrušení.
* Přijměte signál, objekt, zrušení nebo popis úlohy.
* Podporujte zdroje zrušení poskytované pluginy.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Varianta bez varargů. Předejte pole argumentů, které by obdržela metoda `from`:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Časování a skládání

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Požádá o zrušení po `timeout_` sekundách. Hodnota `0` nebo menší požádá okamžitě.

**Případy použití**

* Ohraničte síťový požadavek nebo dlouhé čekání.
* Implementujte časový limit opakování.
* Ochraňte se před zaseknutou vlastní úlohou.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Požádá o zrušení na konci aktuálního snímku.

**Případy použití**

* Zrušte po dokončení aktuálního callbacku.
* Vyhněte se zrušení během úpravy kontejneru.
* Testujte chování „zrušit po jednom cyklu“.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Požádá o zrušení, když o něj požádá kterýkoli vstup. Prázdné `merged()` je již požadováno.

**Případy použití**

* Zkombinujte časový limit, tlačítko zrušení v UI a signál životnosti.
* Umožněte několika systémům zastavit stejnou úlohu.
* Centralizujte zdroje zrušení pro obrazovku.

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"),
	Cancel.from_signal_name(self, &"tree_exiting"))
```

### Cancel.merged_v

```gdscript
static func merged_v(init_array: Array) -> Cancel
```

Varianta bez varargů pro pole hodnot INIT.

<a id="inspection"></a>

## Kontrola

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

Hodnota `true`, jakmile je požadováno zrušení. Nikdy se nevrátí na `false`.

**Případy použití**

* Zkontrolujte, zda už proběhl úklid.
* Vyhněte se naplánování další práce po zrušení.
* Ověřte stav v testech.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Vrací ladicí název, například `&"Cancel.timeout"`. Název není jedinečný.

**Případy použití**

* Logování.
* Popisky v debuggeru.
* Kontrolní výrazy v testech.
