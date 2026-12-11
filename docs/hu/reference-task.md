[Vissza a dokumentáció indexéhez](index.md)

<a id="task-reference"></a>

# Task-referencia

A `Task` egy `Awaitable`, amely egy később meghatározott értéket és egy kooperatív megszakítási forrást reprezentál. Az állapotmodellt lásd a [Fogalmak](concepts.md) oldalon.

```gdscript
var result: Variant = await task.wait(cancel)
```

Miután a `wait()` visszatér, a task mindig teljesített vagy megszakított. A teljesített task visszaadja az eredményét; a megszakított task `null`-t ad vissza.

<a id="constants"></a>

## Állandók

| Állandó | Cél |
| --- | --- |
| `Task.STATE_PENDING` | Függőben, nincsenek várakozók. |
| `Task.STATE_PENDING_WITH_WAITERS` | Függőben, legalább egy várakozó. |
| `Task.STATE_COMPLETED` | Teljesítve; az eredmény elérhető. |
| `Task.STATE_CANCELED` | Megszakítva; nincs eredmény. |
| `Task.SKIP` | Helyettesítő karakter szűrt szignálargumentumokhoz. |

<a id="method-index"></a>

## Metódusindex

| Metódus | Visszatérés | Tipikus használati eset |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Ismert érték becsomagolása. |
| [canceled](#taskcanceled) | `Task` | Hiba vagy azonnali megszakítás reprezentálása. |
| [never](#tasknever) | `Task` | Egy ág függőben tartása, amíg meg nem érkezik a megszakítás. |
| [with_operators](#taskwith_operators) | `Array` | Visszahívásos/kézi teljesítés áthidalása. |
| [from_method_name](#taskfrom_method_name) | `Task` | Metódus vagy korutin awaitelése név alapján. |
| [from_method](#taskfrom_method) | `Task` | `Callable` vagy lambda awaitelése. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Nevesített metódus awaitelése rögzített argumentumokkal. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Ugyanaz, argumentumokkal egy tömbben. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Callable awaitelése rögzített argumentumokkal. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Ugyanaz, argumentumokkal egy tömbben. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Nevesített szignál awaitelése. |
| [from_signal](#taskfrom_signal) | `Task` | `Signal` érték awaitelése. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Egyező szignálkibocsátás awaitelése. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Ugyanaz, szűrővel egy tömbben. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Egyező `Signal` awaitelése. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Ugyanaz, szűrővel egy tömbben. |
| [from](#taskfrom) | `Task` | Dinamikus INIT érték normalizálása. |
| [from_v](#taskfrom_v) | `Task` | Ugyanaz, INIT-tel egy tömbben. |
| [then_method_name](#taskthen_method_name) | `Task` | Folytatás nevesített metódussal. |
| [then_method](#taskthen_method) | `Task` | Folytatás callable-lel. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Folytatás kötött nevesített metódussal. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Ugyanaz, argumentumokkal egy tömbben. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Folytatás kötött callable-lel. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Ugyanaz, argumentumokkal egy tömbben. |
| [then](#taskthen) | `Task` | Dinamikus folytatás normalizálása. |
| [then_v](#taskthen_v) | `Task` | Ugyanaz, folytatással egy tömbben. |
| [all](#taskall) | `Task` | Várakozás az összes eredményre. |
| [all_v](#taskall_v) | `Task` | Ugyanaz, tömbbel. |
| [all_settled](#taskall_settled) | `Task` | Várakozás az összes kimenetre. |
| [all_settled_v](#taskall_settled_v) | `Task` | Ugyanaz, tömbbel. |
| [any](#taskany) | `Task` | Várakozás az első teljesített eredményre. |
| [any_v](#taskany_v) | `Task` | Ugyanaz, tömbbel. |
| [race](#taskrace) | `Task` | Várakozás az első lezárt taskra. |
| [race_v](#taskrace_v) | `Task` | Ugyanaz, tömbbel. |
| [count](#taskcount) | `Task` | Teljesített bemenetek számlálása. |
| [count_v](#taskcount_v) | `Task` | Ugyanaz, tömbbel. |
| [index](#taskindex) | `Task` | Az első teljesített bemenet indexe. |
| [index_v](#taskindex_v) | `Task` | Ugyanaz, tömbbel. |
| [delay](#taskdelay) | `Task` | Alvás megadott másodpercig. |
| [defer](#taskdefer) | `Task` | Folytatás a halasztott sor végén. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Folytatás a következő idle frame elején. |
| [defer_idle](#taskdefer_idle) | `Task` | Folytatás a következő idle frame végén. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Folytatás a következő physics frame elején. |
| [defer_physics](#taskdefer_physics) | `Task` | Folytatás a következő physics frame végén. |
| [unwrap](#taskunwrap) | `Task` | Beágyazott awaitable eredmények lapítása. |
| [load](#taskload) | `Task` | Erőforrás betöltése munkaszálon. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | `all_v` awaitelése egy hívásban. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | `all_settled_v` awaitelése egy hívásban. |
| [wait_any_v](#taskwait_any_v) | `Variant` | `any_v` awaitelése egy hívásban. |
| [wait_race_v](#taskwait_race_v) | `Variant` | `race_v` awaitelése egy hívásban. |
| [wait_count_v](#taskwait_count_v) | `Variant` | `count_v` awaitelése egy hívásban. |
| [wait_index_v](#taskwait_index_v) | `Variant` | `index_v` awaitelése egy hívásban. |
| [wait_delay](#taskwait_delay) | `Variant` | `delay` awaitelése egy hívásban. |
| [wait_defer](#taskwait_defer) | `Variant` | `defer` awaitelése egy hívásban. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | `defer_idle_frame` awaitelése egy hívásban. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | `defer_idle` awaitelése egy hívásban. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | `defer_physics_frame` awaitelése egy hívásban. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | `defer_physics` awaitelése egy hívásban. |
| [wait](#taskwait) | `Variant` | A task awaitelése. |
| [is_pending](#taskis_pending) | `bool` | A függőben lévő állapot vizsgálata. |
| [is_completed](#taskis_completed) | `bool` | A teljesített állapot vizsgálata. |
| [is_canceled](#taskis_canceled) | `bool` | A megszakított állapot vizsgálata. |
| [get_state](#taskget_state) | `int` | A pontos állapotkonstans olvasása. |
| [get_name](#taskget_name) | `StringName` | A debugnév olvasása. |

<a id="creation"></a>

## Létrehozás

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Létrehoz egy már teljesített taskot.

**Használati esetek**

* Szinkron érték visszaadása olyan függvényből, amely egyébként `Task`-ot ad vissza.
* Egy `then` lánc elindítása.
* Alapértelmezett vagy tartalék érték biztosítása.
* Olyan tesztek írása, amelyeknek nem kell várakozniuk.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Létrehoz egy már megszakított taskot. A `wait()` `null`-t ad vissza.

**Használati esetek**

* Sikertelen validáció vagy elérhetetlen művelet reprezentálása.
* Egy lánc rövidre zárása.
* Megszakítási útvonalak tesztelése.

```gdscript
func get_user(id: int) -> Task:
	if id <= 0:
		return Task.canceled()
	return Task.from_method_name(self, &"fetch_user").then_bound_method_name(self, &"parse_user", id)
```

### Task.never

```gdscript
static func never() -> Task
```

Létrehoz egy taskot, amely önmagától soha nem fejeződik be.

**Használati esetek**

* Egy ág függőben tartása, amíg egy másik forrás meg nem szakítja.
* Időtúllépési és megszakítási viselkedés tesztelése.
* Helyőrző hely fenntartása egy kompozícióban.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

A következőt adja vissza: `[task, complete: Callable, cancel: Callable]`.

**Használati esetek**

* Olyan API becsomagolása, amely visszahíváson keresztül jelzi a teljesítést.
* Szerkesztőeszköz számára lehetővé tenni egy task kézi teljesítését.
* Egyedi eseményhíd építése osztály nélkül.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Pontosan egyszer hívd meg a `complete` / `cancel` egyikét.

<a id="methods-and-callables"></a>

## Metódusok és callable-ek

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Meghívja a nevesített metódust, és a visszatérési értékét használja eredményként. A metódus, amelynek egy extra `Callable` argumentuma van, megkapja a task megszakítási callable-jét.

**Használati esetek**

* Egy meglévő korutin, például a `load_level()` becsomagolása.
* A `wait()` metódus általános konvenciójának követése (ez az alapértelmezett név).
* Egy hosszan futó metódus átalakítása komponálható értékké.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Közvetlenül meghív egy `Callable`-t.

**Használati esetek**

* Beágyazott lambda használata.
* Változóban tárolt callable becsomagolása.
* Objektumhivatkozás fenntartásának elkerülése, ha a callable már hordoz egyet.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Meghív egy nevesített metódust elé fűzött argumentumokkal.

**Használati esetek**

* Paraméterezett metódus újrafelhasználása.
* Részleges alkalmazás (`load("a")`, `load("b")`).
* A hívási hely rövidítése egy kompozícióban.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Nem vararg változat argumentumtömbhöz. Akkor használd, amikor az argumentumok dinamikusan épülnek fel.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Meghív egy callable-t elé fűzött argumentumokkal.

**Használati esetek**

* A fogadó és az argumentumok hozzákötése egy lambdához.
* Egy általános callable átalakítása argumentum nélküli műveletté.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Nem vararg változat argumentumtömbhöz.

<a id="signals"></a>

## Szignálok

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Megvárja a nevesített szignál következő kibocsátását. Az eredmény a szignálargumentumok `Array`-je.

**Használati esetek**

* Egyszeri értesítés awaitelése.
* UI/animáció/hang befejezési szignál awaitelése.
* A `completed` szignálkonvenció követése (ez az alapértelmezett név).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Megvár egy `Signal` értéket.

**Használati esetek**

* A hívónak már van szignálobjektuma.
* Szignál átadása egy általános API-n keresztül.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Megvár egy olyan szignálkibocsátást, amelynek argumentumai illeszkednek a szűrőre.

**Használati esetek**

* Várakozás egy adott entitásazonosítóra.
* Várakozás egy adott állapotátmenetre.
* A nem kapcsolódó kibocsátások figyelmen kívül hagyása.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Nem vararg változat szűrőtömbhöz.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Szűrt változat, amely `Signal` értéket fogad.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Nem vararg változat szűrőtömbhöz.

<a id="normalization"></a>

## Normalizálás

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Egy dinamikus INIT értéket taskká normalizál. Lásd az [INIT-táblázatot](concepts.md#init-normalization).

**Használati esetek**

* Olyan általános API építése, amely értéket, callable-t, szignált vagy taskot fogad.
* Konfiguráció deszerializálása taskforrássá.
* Plugin által biztosított taskleírások támogatása.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

A `from` nem vararg változata.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Folytatások

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Egy nevesített metódust futtat, miután ez a task teljesített állapotba kerül.

**Használati esetek**

* Szekvenciális folyamat: betöltés → parse-olás → alkalmazás.
* Eredmény utófeldolgozása awaitek beágyazása nélkül.
* Minden lépés nevesített metódusként tartása.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Ha ez a task megszakításra kerül, a folytatás nem hívódik meg, és a visszaadott task megszakított lesz.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Egy callable-t futtat, miután ez a task teljesített állapotba kerül.

**Használati esetek**

* Beágyazott átalakítás.
* Eredmény átalakítása más formára.
* Olyan korutin indítása, amelynek szüksége van az előző eredményre.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Teljesítés után egy nevesített metódust futtat elé fűzött argumentumokkal.

**Használati esetek**

* Paraméterezett utófeldolgozó metódus újrafelhasználása.
* Konfiguráció átadása a következő lépésnek.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Nem vararg változat argumentumtömbhöz.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Teljesítés után egy callable-t futtat elé fűzött argumentumokkal.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Nem vararg változat argumentumtömbhöz.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normalizál egy dinamikus folytatást. Elfogad értéket, taskot, `wait()` metódussal rendelkező objektumot, callable-t vagy összetett leírást.

**Használati esetek**

* Adatokból pipeline-ok építése.
* Folytatás egyszerű értékkel, amikor nincs szükség munkára.
* A megfelelő `then_*` változatra való továbbítás.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

A `then` nem vararg változata.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Kombinátorok

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Megvárja, hogy minden bemenet teljesüljön. Eredmény: az eredmények `Array`-je a bemeneti sorrendben. Megszakít, ha bármely bemenet megszakad. Az üres bemenet `[]` eredménnyel teljesül.

**Használati esetek**

* Független munkák párhuzamos futtatása.
* Több erőforrás betöltése jelenetbe lépés előtt.
* Eredmények gyűjtése több szolgáltatástól.

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
])
```

### Task.all_v

```gdscript
static func all_v(init_array: Array) -> Task
```

Az `all` nem vararg változata.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Megvárja, hogy minden bemenet lezáruljon, akár teljesített, akár megszakított. Eredmény: `Task` objektumok `Array`-je. Soha nem szakít meg egy bemenet miatt.

**Használati esetek**

* Az összes takarítási vagy validációs lépés futtatása akkor is, ha néhány meghiúsul.
* Elem szintű siker/kudarc jelentése.
* Hibák vizsgálata a köteg megszakítása nélkül.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Az `all_settled` nem vararg változata.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Az első **teljesített** bemenet eredményével teljesül. Megszakít, amikor minden bemenet megszakad. Az üres bemenet megszakítást eredményez.

**Használati esetek**

* A leggyorsabb sikeres válasz kiválasztása.
* Több tükör vagy gyorsítótár kipróbálása.
* Várakozás több alternatív szignál egyikére.

```gdscript
var result: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data"),
	Task.http_get("https://backup.example/data"),
])
```

### Task.any_v

```gdscript
static func any_v(init_array: Array) -> Task
```

Az `any` nem vararg változata.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Amikor az első bemenet **lezárul**, akkor teljesül, még akkor is, ha az a bemenet megszakított volt. Az eredmény a lezárt bemenet `Task`-ként. Az üres bemenet örökre függőben marad.

**Használati esetek**

* Annak észlelése, melyik művelet fejeződött be először, a hibát is beleértve.
* Elsőként befejeződő minta megvalósítása, ahol a hiba is információ.
* Kombinálás `Cancel.timeout`-tal, amikor egy függőben lévő üres race-t korlátozni kell.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
elif winner.is_canceled():
	print("first operation failed")
```

### Task.race_v

```gdscript
static func race_v(init_array: Array) -> Task
```

A `race` nem vararg változata.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Megvárja, hogy minden bemenet lezáruljon, és visszaadja a teljesített bemenetek számát.

**Használati esetek**

* Jelentés arról, hogy N műveletből hány sikerült.
* Részleges siker pontozása.
* Kötegelt eredmények összesítése az egyes taskok megtartása nélkül.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

A `count` nem vararg változata.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Az első teljesített bemenet nulla alapú indexével teljesül. Megszakít, ha minden bemenet megszakad. Az üres bemenet megszakítást eredményez.

**Használati esetek**

* Annak ismerete, melyik alternatíva sikerült.
* Egyező erőforrás vagy végpont kiválasztása pozíció alapján.
* Annak diagnosztizálása, melyik szignál sült el először.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Az `index` nem vararg változata.

<a id="timing"></a>

## Időzítés

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

`timeout` másodpercig vár. Az eredmény `timeout`. A negatív időtúllépés megszakítást eredményez; a nulla azonnal `0.0`-lel teljesül.

**Használati esetek**

* Ütemezés: cooldownok, animációs késleltetések, újrapróbálkozási várakozás.
* Tartalék biztosítása időtúllépés után `Task.any` használatával.
* A várt task megszakítása `Cancel.timeout` segítségével.
* Késleltetés pipeline folytatása előtt.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Az aktuális halasztott hívási sor végén teljesül. Eredmény: `null`.

**Használati esetek**

* Hagyd, hogy az aktuális szignál/visszahívás befejeződjön a folytatás előtt.
* Konténer újraelérésének elkerülése módosítás közben.
* Hosszú szinkron ciklus felosztása több körre.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

A következő idle frame elején teljesül. Eredmény: process delta.

**Használati esetek**

* Várakozás egy renderelt frame-re.
* Szinkronizálás `_process`-vezérelt vizuális elemekkel.
* Időzítésmérések tesztekben.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

A következő idle frame végén teljesül. Eredmény: process delta.

**Használati esetek**

* Várakozás, amíg a frame összes idle feldolgozása lefut.
* Munka halasztása, amíg az elrendezés/animáció frissítései lezárulnak.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

A következő physics frame elején teljesül. Eredmény: physics delta.

**Használati esetek**

* Szinkronizálás a fizikai feldolgozással.
* Physics frame időzítésének mérése.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

A következő physics frame végén teljesül. Eredmény: physics delta.

**Használati esetek**

* Várakozás a fizikai feloldásra folytatás előtt.
* Változtatások halasztása a fizikai visszahívások utánig.

<a id="results"></a>

## Eredmények

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Kibontja a beágyazott `Awaitable` eredményeket. A `0` becsomagolja az aktuális taskot kibontás nélkül; a negatív mélység megszakítást eredményez.

**Használati esetek**

* Egy metódus `Task`-ot ad vissza, és a hívó az értékét szeretné.
* Beágyazott kompozíciók lapítása.
* Heterogén API normalizálása.

```gdscript
var value: Variant = await Task
	.completed(Task.completed(123))
	.unwrap()
	.wait()
```

## I/O

### Task.load

```gdscript
static func load(resource_path: String, resource_type: StringName, cache_mode := ResourceLoader.CACHE_MODE_IGNORE) -> Task
```

Betölt egy erőforrást egy munkaszálon. Az erőforrással teljesül, vagy hiba esetén megszakítást eredményez.

**Használati esetek**

* Jelenetek/erőforrások betöltése a fő szál blokkolása nélkül.
* Több erőforrás párhuzamos betöltése `all` használatával.
* Eszközök előtöltése átmenet előtt.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

A HTTP factory-k ugyanazt az eredményformátumot használják:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

A negatív időtúllépés megszakítást eredményez; a `0` azt jelenti, hogy nincs időtúllépés. A hibás állapotkódok, például a `404`, továbbra is válasszal teljesülnek; csak a kérési hibák és az időtúllépések szakítanak meg.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Használati esetek:** JSON/API-adatok lekérése, végpont lekérdezése, fájl letöltése.

```gdscript
var response: Variant = await Task.http_get("https://example.com/api", [], 5.0).wait()
if response.status_code != 200:
	push_warning(response.body.get_string_from_utf8())
else:
	var data: Variant = JSON.parse_string(response.body.get_string_from_utf8())
```

### Task.http_head

```gdscript
static func http_head(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Használati esetek:** annak ellenőrzése, hogy létezik-e egy erőforrás; fejlécek olvasása a törzs letöltése nélkül.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Használati esetek:** űrlap elküldése, erőforrás létrehozása, JSON küldése (`body` sztringként).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Használati esetek:** erőforrás lecserélése, teljes dokumentum feltöltése.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Használati esetek:** erőforrás eltávolítása, törzs küldése a törlési kéréssel.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Használati esetek:** engedélyezett metódusok felderítése (CORS-stílusú preflight), API-képességek vizsgálata.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Használati esetek:** erőforrás részleges frissítése, minimális változásdokumentum küldése.

<a id="wait-helpers"></a>

## Várakozási segédfüggvények

Ezek egy hívásban létrehoznak egy taskot és awaitelik. Mindegyik elfogad egy opcionális `cancel: Cancel` utolsó argumentumot. Akkor használd őket, ha nem kell a taskot utólag vizsgálni; hozd létre explicit módon a taskot, ha szükséged van az `is_completed()` / `is_canceled()` értékére.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Megvárja az `all_v`-t. Visszaadja az eredménytömböt, vagy `null`-t, ha megszakított.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Megvárja az `all_settled_v`-t. Taskok tömbjét adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Megvárja az `any_v`-t. Az első teljesített eredményt adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Megvárja a `race_v`-t. Az első lezárt taskot adja vissza, vagy `null`-t, ha a külső várakozás megszakított.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Megvárja a `count_v`-t. A teljesített bemenetek számát adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Megvárja az `index_v`-t. Az első teljesített indexet adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Megvárja a `delay`-t. A késleltetési értéket adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Megvárja a `defer`-t. `null`-t ad vissza, akár teljesített, akár megszakított; használd közvetlenül a `Task.defer()`-t, ha meg kell különböztetned.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Megvárja a `defer_idle_frame`-et. A process deltát adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Megvárja a `defer_idle`-t. A process deltát adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Megvárja a `defer_physics_frame`-et. A physics deltát adja vissza, vagy `null`-t, ha megszakított.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Megvárja a `defer_physics`-t. A physics deltát adja vissza, vagy `null`-t, ha megszakított.

<a id="inspection"></a>

## Vizsgálat

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Megvárja, amíg a task lezárul. Visszaadja az eredményt, vagy `null`-t, ha megszakított.

**Használati esetek**

* Szignál/metódus eredményének olvasása.
* Csatlakozás egy kompozícióhoz.
* Időtúllépés vagy külső megszakítás alkalmazása.

`await`-tel kell használni. Ha a task már lezárt, azonnal visszatér.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true`, amíg sem nem teljesített, sem nem megszakított.

**Használati esetek**

* Duplikált munka indításának elkerülése.
* Annak eldöntése, hogy egy tasknak még szüksége van-e megszakítási forrásra.
* Kezdeti állapot ellenőrzése tesztekben.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true`, ha elérhető eredmény.

**Használati esetek**

* Egy teljesített `null` eredmény megkülönböztetése a megszakítástól.
* Task ellenőrzése felébredés után.
* Kötegelt eredmény validálása.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true`, ha a taskot megszakították.

**Használati esetek**

* Időtúllépés/hiba jelentése.
* Takarítási logika elágaztatása.
* Megszakítás ellenőrzése tesztekben.

### Task.get_state

```gdscript
func get_state() -> int
```

Visszaadja a `Task.STATE_*` állandók egyikét.

**Használati esetek**

* Naplózás és diagnosztika.
* Mindkét függőben lévő állapot megkülönböztetése.
* Az állapotot szerializáló protokollkód.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Visszaad egy debugnevet, például `&"Task.delay"`. A név nem egyedi.

**Használati esetek**

* Naplóüzenetek.
* Debugger-címkék.
* Tesztellenőrzések.
