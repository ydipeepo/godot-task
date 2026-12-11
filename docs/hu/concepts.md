[Vissza a dokumentáció tartalomjegyzékéhez](index.md)

<a id="concepts"></a>

# Fogalmak

Ez az oldal az API mögötti modellt magyarázza. Metódusonkénti részletekért lásd a
[Task referenciát](reference-task.md) és a [Cancel referenciát](reference-cancel.md).

## Awaitable

Az `Awaitable` a minimális interfész:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

A `wait()` metódust `await`-tel kell meghívni. A következőt adja vissza:

* az eredményt, amikor a művelet **befejeződött**;
* `null`-t, amikor a művelet **megszakadt**.

A `Task` a fő implementáció. Ne implementálja közvetlenül az `Awaitable`-t; származzon
inkább a [CustomTask](reference-custom.md) osztályból.

<a id="task-lifecycle"></a>

## Task életciklusa

```mermaid
stateDiagram-v2
    state "STATE_PENDING" as Pending
    state "STATE_PENDING_WITH_WAITERS" as PendingWithWaiters
    state "STATE_COMPLETED" as Completed
    state "STATE_CANCELED" as Canceled

    [*] --> Pending
    Pending --> PendingWithWaiters: wait()
    PendingWithWaiters --> PendingWithWaiters: more waiters
    Pending --> Completed: complete
    PendingWithWaiters --> Completed: complete
    Pending --> Canceled: cancel
    PendingWithWaiters --> Canceled: cancel
    Completed --> [*]
    Canceled --> [*]
```

A `Task` mindig pontosan egy állapotban van:

| Konstans | Érték | Jelentés | Végállapot |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Még nincs eredmény, egyetlen hívó sem vár. | Nem |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Még nincs eredmény, legalább egy hívó a `wait()`-ben van. | Nem |
| `Task.STATE_COMPLETED` | 2 | Az eredmény elérhető. | Igen |
| `Task.STATE_CANCELED` | 3 | Nincs eredmény. | Igen |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Miután egy feladat befejeződött vagy megszakadt, soha többé nem változik. Az
`await task.wait(...)` után a feladat mindig vagy befejezett, vagy megszakított.

<a id="reading-the-result"></a>

### Az eredmény olvasása

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Egy befejezett feladat jogosan adhat vissza `null`-t. Ha a `null` érvényes eredmény,
`await` után mindig ellenőrizze az `is_completed()` / `is_canceled()` metódust. Ugyanez
vonatkozik az `all_settled()`-re, amely `Task` objektumok tömbjét adja vissza nyers
értékek helyett.

<a id="inspection"></a>

### Ellenőrzés

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Használja az `is_pending()` metódust ahelyett, hogy kézzel hasonlítaná össze mindkét
pending konstanst.

<a id="cancellation"></a>

## Megszakítás

```mermaid
sequenceDiagram
    participant Caller
    participant Task
    participant Cancel

    Caller->>Task: await task.wait(cancel)
    Task->>Cancel: observe requested
    Cancel-->>Task: requested
    Task->>Task: STATE_CANCELED
    Task-->>Caller: null
```

A `Cancel` egyirányú kérés:

```text
pending -> requested (terminal)
```

Együttműködő. A feladat figyeli a `wait()`-nek átadott `Cancel`-t:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Amikor a `Cancel` megszakítást kér, miközben a feladat függőben van:

1. A `wait()` `null`-t ad vissza.
2. A feladat állapota `STATE_CANCELED` lesz.
3. A feladat által birtokolt erőforrások véglegesítődnek.

Ha a feladat már befejeződött, egy már kért `Cancel` átadása nem dobja el az
eredményt; a `wait()` azonnal visszaadja a tárolt eredményt.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### A megszakítás a feladat része, nem csak a várakozásé

A várakozás megszakítása megszakítja a feladatot. Ez szándékos: egy megszakított
`Task` lezárt érték, amelyet más feladatok megfigyelhetnek. Ez azt is jelenti, hogy a
feladatot nem szabad újra felhasználni, miután a várakozását megszakították.

<a id="combining-cancellation-sources"></a>

### Megszakítási források kombinálása

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

Egy üres `Cancel.merged()` már kérve van. A `Cancel.merged(a, b)` akkor lesz kérve,
amint bármely bemenet kérve van.

<a id="propagating-cancellation-through-a-chain"></a>

### Megszakítás továbbítása láncon keresztül

Amikor egy feladat egy másik feladatra vár, és a szülő lezárásakor le kell állítania
a gyermeket, használja a `CustomTask.get_cascade_cancel()` metódust:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

A visszaadott `Cancel` akkor lesz kérve, amikor a szülő befejeződik **vagy**
megszakad. Ez megakadályozza az árva gyermekvárakozásokat, amikor egy
kompozíciónak csak egy ágára van szükség.

Egy egyedi feladatnál, amely egy másik `CustomTask`-ra vár, a `wait()` helyett
használja a `temporary_wait(self)` / `temporary_release(self)` metódust. Lásd:
[Egyedi feladatok és megszakítások](reference-custom.md).

<a id="task-sources"></a>

## Feladatforrások

<a id="completed-canceled-and-never"></a>

### Befejezett, megszakított és soha

| Gyártó | Állapot | Eredmény |
| --- | --- | --- |
| `Task.completed(value)` | Befejezett | `value` |
| `Task.canceled()` | Megszakított | `null` |
| `Task.never()` | Függőben | Soha nem fejeződik be `Cancel` nélkül |
| `Task.with_operators()` | Függőben | A visszaadott callable-ekkel zárul le |

A `Task.with_operators()` a következőt adja vissza: `[task, complete, cancel]`.
Pontosan egyet hívjon meg a `complete` vagy a `cancel` közül, és csak egyszer hívja
meg.

<a id="methods-and-coroutines"></a>

### Metódusok és korutinok

A `Task.from_method` / `from_method_name` meghívja a metódust, és a visszatérési
értékét használja eredményként. A metódus lehet korutin (használjon benne `await`-et).

Ha a metódus egy további `Callable`-t fogad el utolsó argumentumként, a feladat
átadja neki a saját megszakítási callable-jét:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

A bound változatoknál a megadott argumentumok előre kerülnek:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Szignálok

A szignálra épülő feladat a következő kibocsátáskor fejeződik be. Eredménye a
szignál argumentumainak `Array`-je:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

A szűrt változatok egyező kibocsátásra várnak:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* A szűrő méretének meg kell egyeznie a szignál argumentumainak számával.
* A `Task.SKIP` / `Cancel.SKIP` bármely értékre illeszkedik az adott argumentumnál.
* Szűrők nélkül az első kibocsátás nyer.

<a id="delay-and-frame-boundaries"></a>

### Késleltetés és képkockahatárok

| Gyártó | Befejeződés ideje | Eredmény |
| --- | --- | --- |
| `Task.delay(t)` | `t` másodperc után | `t` |
| `Task.defer()` | Az aktuális halasztott sor végén | `null` |
| `Task.defer_idle_frame()` | A következő idle képkocka elején | process delta |
| `Task.defer_idle()` | A következő idle képkocka végén | process delta |
| `Task.defer_physics_frame()` | A következő fizikai képkocka elején | physics delta |
| `Task.defer_physics()` | A következő fizikai képkocka végén | physics delta |

A negatív időtúllépéssel hívott `Task.delay` megszakított feladatot ad vissza; a nulla
azonnal befejeződik `0.0`-val. Az `ignore_pause` és az `ignore_time_scale`
továbbítódik a mögöttes `SceneTreeTimer`-nek.

<a id="resource-loads-and-http"></a>

### Erőforrásbetöltések és HTTP

A `Task.load` munkaszálat használ, és a betöltött erőforrással fejeződik be. A
`Task.http_*` az `HTTPRequest`-et használja, és egy eredményszótárral fejeződik be:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Mindkettő megszakad hiba esetén. A HTTP-hibakódok, például a `404`, továbbra is
befejeződnek választörzzsel; csak a kérési hibák és az időtúllépések szakítják meg a
feladatot.

<a id="composition-semantics"></a>

## Kompozíciós szemantika

```mermaid
flowchart TD
    Start["Multiple INIT values"] --> NeedAll{"Need every result?"}
    NeedAll -->|Yes| FailFast{"Cancel on first failure?"}
    FailFast -->|Yes| All["Task.all"]
    FailFast -->|No| AllSettled["Task.all_settled"]
    NeedAll -->|No| First{"Only the first completion?"}
    First -->|Yes| Any["Task.any"]
    First -->|No| Race["Task.race"]
    Start -->|"Count or index"| Aggregate["Task.count / Task.index"]
```

### all

Akkor fejeződik be, amikor **minden** bemenet befejeződik. Az eredmény egy `Array` a
bemenetek sorrendjében. Megszakad, ha bármely bemenet megszakad. Az üres bemenet
`[]`-val fejeződik be.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Akkor fejeződik be, amikor **minden** bemenet lezárult, akár befejezett, akár
megszakított. Az eredmény `Task` objektumok `Array`-je. Az üres bemenet `[]`-val
fejeződik be.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

A **legelső befejezett** bemenet eredményével fejeződik be. Megszakad, amikor minden
bemenet megszakad. Az üres bemenet azonnal megszakad.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Akkor fejeződik be, amikor **bármely** bemenet lezárul, beleértve egy megszakított
bemenetet is. Az eredmény a lezárt bemenet `Task`-ként, nem a nyers értéke. Az üres
bemenet örökre függőben marad.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Különbség az `any`-hez képest: az `any` egy **befejezett** értékre vár, és figyelmen
kívül hagyja a megszakított bemeneteket, amíg mind meg nem szakad; a `race` elfogadja
az első **lezárt** bemenetet, még ha megszakított is.

<a id="count-and-index"></a>

### count és index

A `count` az összes bemenet lezárulása után a befejezett bemenetek számával fejeződik
be. Az `index` az első befejezett bemenet nullától számozott indexével fejeződik be,
és megszakad, ha minden bemenet megszakad.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Üres bemenet összefoglalója

| Gyártó | Üres bemenet viselkedése |
| --- | --- |
| `all` | `[]`-val fejeződik be |
| `all_settled` | `[]`-val fejeződik be |
| `any` | megszakad |
| `race` | örökre függőben marad |
| `count` | `0`-val fejeződik be |
| `index` | megszakad |
| `Cancel.merged` | azonnal kérve |

<a id="init-normalization"></a>

## INIT normalizálás

A `Task.from(...)` ezzel a prioritással normalizálja az argumentumait. Az alsóbb sorok
alacsonyabb prioritásúak.

| INIT | Kiosztás |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name`, ha a metódus létezik; különben `from_filtered_signal_name`, ha a szignál létezik |
| `Object, String` | `from_method_name`, ha a metódus létezik; különben `from_signal_name`, ha a szignál létezik |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | becsomagolja a feladatot; egy már megszakított feladat megszakítottá válik |
| `Object` | `from_method_name(object, &"wait")`, ha rendelkezik `wait()`-vel; különben `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Egyszerű érték | `completed(value)` |

A `Task.then(...)` ugyanezt az elvet használja, de a megfelelő `then_*` metódusokhoz
irányít.

A `Cancel.from(...)` saját normalizálással rendelkezik:

| INIT | Kiosztás |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | becsomagolja; egy már kért `Cancel` kértté válik |
| `Object` | `from_signal_name(object, &"completed")` |
| Üres | `canceled()` |
| Bármi más | kért `Cancel` (és egy hibaüzenet) |

<a id="monitoring-and-deadlocks"></a>

## Figyelés és holtpontok

```mermaid
flowchart TD
    Frame["Once per frame"] --> Patrol["Patrol monitored objects"]
    Patrol --> Pending{"Still pending?"}
    Pending -->|No| Drop["Remove from patrol"]
    Pending -->|Yes| Check{"is_indefinitely_pending()?"}
    Check -->|No| Reset["Reset strike count"]
    Check -->|Yes| Strike["Increment strike count"]
    Strike --> Confirm{"strikes >= confirm_frames?"}
    Confirm -->|No| Keep["Keep monitoring"]
    Confirm -->|Yes| Settle["Cancel task / request cancel"]
    Settle --> Follow{"Follow-up passes left?"}
    Follow -->|Yes| Patrol
    Follow -->|No| Frame
```

Az egyedi feladatoknak és megszakításoknak, amelyek örökké várhatnak, a
`MonitoredCustomTask` / `MonitoredCustomCancel` osztályból kell származniuk, és
implementálniuk kell az `is_indefinitely_pending()` metódust.

A bővítmény képkockánként egyszer ellenőrzi a függőben lévő figyelt objektumokat. A
holtpont csak akkor igazolódik, ha az `is_indefinitely_pending()` `true`-t ad vissza
`godot_task/monitor/confirm_frames` egymást követő ellenőrzés során (alapértelmezés:
`2`). Amikor megerősítést nyer:

* egy figyelt feladat megszakad a `release_cancel()` révén;
* egy figyelt `Cancel` kérve lesz a `request()` révén.

Egy észlelés után a figyelő ugyanabban a képkockában legfeljebb
`godot_task/monitor/max_recursion` utóellenőrzést futtathat, hogy lezárja a
holtpontba került feladattól függő feladatokat.

A figyelést a `godot_task/monitor/*` projektbeállítások vezérlik. Ez a hibák elleni
biztonsági háló, nem normál vezérlésfolyam-mechanizmus.

<a id="errors-and-debug-settings"></a>

## Hibák és hibakeresési beállítások

A gyártómetódusok ellenőrzik a bemeneteiket. Hiba esetén egy bővítményüzenetet írnak
ki (kivéve, ha a `godot_task/debug/suppress_error_message` engedélyezve van), és
megszakított feladatot/`Cancel`-t adnak vissza dobás helyett.

A szigorú metódus- és szignálvalidáció korán elutasíthatja a szignatúrákat:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Belső osztályok

Az aláhúzással kezdődő nevű osztályok és fájlok (például `_Autoload.gd`,
`_Completed.gd`, `_From*.gd`) implementációs részletek. Használja inkább a nyilvános
gyártókat és kiterjesztési alaposztályokat.
