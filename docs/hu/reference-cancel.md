[Vissza a dokumentáció indexéhez](index.md)

<a id="cancel-reference"></a>

# Cancel referencia

`Cancel` egyirányú megszakítási kérés. Függő állapotban indul, egyszer vált megszakítást kérő állapotba, és soha nem tér vissza függő állapotba.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

A megszakítás szemantikájáról lásd a [Fogalmak](concepts.md#cancellation) oldalt.

<a id="members"></a>

## Tagok

### Cancel.SKIP

Helyettesítő (wildcard) érték szűrt jelargumentumokhoz.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Pontosan egyszer kerül kibocsátásra, amikor megszakítást kérnek. Ha a kérés már megtörténhetett, inkább az `is_requested()` hívást használja.

**Használati esetek**

* Azonnal futtasson takarítást, amikor egy megszakítási forrás aktiválódik.
* Frissítse a felületet (egy gomb engedélyezése/letiltása).
* Kapcsoljon össze egy `Cancel`-t egy másik rendszerrel.

<a id="method-index"></a>

## Metódusindex

| Metódus | Visszatérés | Tipikus használati eset |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Már megszakítást kérő forrás. |
| [with_operators](#cancelwith_operators) | `Array` | Kézi/külső megszakítás. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Megszakítás, amikor egy megnevezett jel kibocsátódik. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Megszakítás, amikor egy `Signal` kibocsátódik. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Megszakítás egyező kibocsátáskor. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Ugyanaz, a szűrővel egy tömbben. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Szűrt változat `Signal`-hez. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Ugyanaz, a szűrővel egy tömbben. |
| [from](#cancelfrom) | `Cancel` | Dinamikus INIT érték normalizálása. |
| [from_v](#cancelfrom_v) | `Cancel` | Ugyanaz, az INIT tömbbel. |
| [timeout](#canceltimeout) | `Cancel` | Határidő. |
| [deferred](#canceldeferred) | `Cancel` | Megszakítás az aktuális képkocka végén. |
| [merged](#cancelmerged) | `Cancel` | Megszakítási források kombinálása. |
| [merged_v](#cancelmerged_v) | `Cancel` | Ugyanaz, egy tömbbel. |
| [is_requested](#cancelis_requested) | `bool` | A megszakítás állapotának olvasása. |
| [get_name](#cancelget_name) | `StringName` | Hibakeresési név. |

<a id="creation"></a>

## Létrehozás

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Létrehoz egy már megszakítást kérő `Cancel` objektumot.

**Használati esetek**

* Azonnali megszakítás reprezentálása.
* Egy `Cancel`-t visszaadó metódus rövidre zárása.
* Megszakítási útvonalak tesztelése.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

`[cancel, request: Callable]` értéket ad vissza.

**Használati esetek**

* Nem jelalapú esemény (metódushívás, felületi művelet) áthidalása.
* Szerkesztőeszköz számára kézi megszakításkérés engedélyezése.
* Egyéni `Cancel` létrehozása osztály nélkül.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

A `request`-et egyszer hívja meg. A későbbi hívásokat a rendszer figyelmen kívül hagyja.

<a id="signal-sources"></a>

## Jelforrások

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Megszakítást kér, amikor a megnevezett jel kibocsátódik.

**Használati esetek**

* Feladat megszakítása, amikor egy csomópont kilép a fából vagy egy párbeszédablak bezárul.
* Meglévő `completed` jel használata (ez az alapértelmezett név).
* Hosszan futó várakozás összekötése egy élettartam-jellel.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Megszakítást kér, amikor a `Signal` kibocsátódik.

**Használati esetek**

* A hívónak már van jelobjektuma.
* Jel továbbítása egy általános API-n keresztül.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Megszakítást kér egyező jelkibocsátáskor.

**Használati esetek**

* Csak akkor szakítson meg, amikor egy adott elem eltávolításra kerül.
* A nem kapcsolódó állapotváltozások figyelmen kívül hagyása.
* Szűrés azonosító alapján, a többi argumentumnál pedig a `Cancel.SKIP` használata.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Nem vararg változat szűrőtömbhöz.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Szűrt változat, amely `Signal` értéket fogad.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Nem vararg változat szűrőtömbhöz.

<a id="normalization"></a>

## Normalizálás

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Dinamikus INIT értéket `Cancel` értékké normalizál. Lásd a [Cancel INIT táblázatot](concepts.md#init-normalization).

**Használati esetek**

* Általános megszakítási API építése.
* Jel, objektum, cancel vagy feladatleírás elfogadása.
* Beépülő modulok által biztosított megszakítási források támogatása.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Nem vararg változat. Adja át azt az argumentumtömböt, amelyet a `from` kapott volna:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Időzítés és összeállítás

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Megszakítást kér `timeout_` másodperc után. A `0` vagy annál kisebb érték azonnal megszakítást kér.

**Használati esetek**

* Hálózati kérés vagy hosszú várakozás korlátozása.
* Újrapróbálkozási határidő megvalósítása.
* Védelem egy elakadt egyéni feladat ellen.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Megszakítást kér az aktuális képkocka végén.

**Használati esetek**

* Megszakítás, miután az aktuális visszahívás befejeződött.
* A megszakítás elkerülése, miközben egy konténer módosítás alatt áll.
* A „megszakítás egy kör után” viselkedés tesztelése.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Megszakítást kér, amikor bármely bemenet kér. Egy üres `merged()` már eleve megszakítást kér.

**Használati esetek**

* Határidő, felületi megszakítógomb és élettartam-jel kombinálása.
* Több rendszer számára ugyanazon feladat leállításának engedélyezése.
* Egy képernyő megszakítási forrásainak központosítása.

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

Nem vararg változat INIT értékek tömbjéhez.

<a id="inspection"></a>

## Vizsgálat

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true` értéket ad, ha a megszakítást egyszer már kérték. Soha nem tér vissza `false` értékre.

**Használati esetek**

* Annak ellenőrzése, hogy a takarítás már lefutott-e.
* További munka ütemezésének elkerülése megszakítás után.
* Állapot ellenőrzése tesztekben.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Hibakeresési nevet ad vissza, például `&"Cancel.timeout"`. A név nem egyedi.

**Használati esetek**

* Naplózás.
* Hibakereső címkék.
* Tesztelési állítások.
