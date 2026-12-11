[Zpět na index dokumentace](index.md)

<a id="concepts"></a>

# Koncepty

Tato stránka vysvětluje model stojící za API. Podrobnosti k jednotlivým metodám najdete v
[referenční příručce Task](reference-task.md) a [referenční příručce Cancel](reference-cancel.md).

## Awaitable

`Awaitable` je minimální rozhraní:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` se musí volat s `await`. Vrací:

* výsledek, když operace **byla dokončena**;
* `null`, když operace **byla zrušena**.

`Task` je hlavní implementace. Neimplementujte `Awaitable` přímo; odvoďte raději z [CustomTask](reference-custom.md).

<a id="task-lifecycle"></a>

## Životní cyklus Task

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

`Task` je vždy přesně v jednom stavu:

| Konstanta | Hodnota | Význam | Koncový |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Zatím žádný výsledek, žádný volající nečeká. | Ne |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Zatím žádný výsledek, alespoň jeden volající je ve `wait()`. | Ne |
| `Task.STATE_COMPLETED` | 2 | Výsledek je k dispozici. | Ano |
| `Task.STATE_CANCELED` | 3 | Neexistuje žádný výsledek. | Ano |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Jakmile je úloha dokončena nebo zrušena, už se nikdy nemění. Po
`await task.wait(...)` je úloha vždy buď dokončená, nebo zrušená.

<a id="reading-the-result"></a>

### Čtení výsledku

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Dokončená úloha může oprávněně vrátit `null`. Když je `null` platný výsledek,
po čekání vždy zkontrolujte `is_completed()` / `is_canceled()`. Totéž platí
pro `all_settled()`, které vrací pole objektů `Task`, nikoli surové hodnoty.

<a id="inspection"></a>

### Kontrola

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Použijte `is_pending()` místo ručního porovnávání s oběma konstantami pending.

<a id="cancellation"></a>

## Zrušení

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

`Cancel` je jednosměrný požadavek:

```text
pending -> requested (terminal)
```

Je kooperativní. Úloha sleduje cancel předaný do `wait()`:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Když cancel požádá o zrušení, zatímco je úloha ve stavu pending:

1. `wait()` vrátí `null`.
2. Stav úlohy se změní na `STATE_CANCELED`.
3. Všechny prostředky vlastněné úlohou se finalizují.

Pokud je úloha již dokončena, předání již požadovaného cancelu nezahodí
výsledek; `wait()` okamžitě vrátí uložený výsledek.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### Zrušení je součástí úlohy, nejen čekání

Zrušení čekání zruší úlohu. To je záměr: zrušený `Task` je vyřízená hodnota,
kterou mohou ostatní úlohy pozorovat. Znamená to také, že úloha by se neměla
znovu používat poté, co bylo její čekání zrušeno.

<a id="combining-cancellation-sources"></a>

### Kombinování zdrojů zrušení

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

Prázdné `Cancel.merged()` je již požadováno. `Cancel.merged(a, b)` se stane
požadovaným, jakmile je požadován kterýkoli vstup.

<a id="propagating-cancellation-through-a-chain"></a>

### Šíření zrušení řetězcem

Když úloha čeká na jinou úlohu a měla by zastavit podřízenou úlohu, když se
rodičovská úloha vyřídí, použijte `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Vrácený cancel je požadován, když se rodičovská úloha **dokončí** nebo **zruší**.
Tím se zabrání osiřelým čekáním podřízených úloh, když je potřeba jen jedna
větev skládání.

Pro vlastní úlohu, která čeká na jiný `CustomTask`, použijte
`temporary_wait(self)` / `temporary_release(self)` místo `wait()`. Viz
[Vlastní úlohy a zrušení](reference-custom.md).

<a id="task-sources"></a>

## Zdroje Task

<a id="completed-canceled-and-never"></a>

### Dokončené, zrušené a nikdy nevyřízené

| Tovární metoda | Stav | Výsledek |
| --- | --- | --- |
| `Task.completed(value)` | Dokončeno | `value` |
| `Task.canceled()` | Zrušeno | `null` |
| `Task.never()` | Čeká | Nikdy se nedokončí bez `Cancel` |
| `Task.with_operators()` | Čeká | Vyřízeno vrácenými callable objekty |

`Task.with_operators()` vrací `[task, complete, cancel]`. Zavolejte právě jednu
z `complete` nebo `cancel`, a to jednou.

<a id="methods-and-coroutines"></a>

### Metody a korutiny

`Task.from_method` / `from_method_name` volá metodu a její návratovou hodnotu
použije jako výsledek. Metoda může být korutina (použijte v ní `await`).

Pokud metoda přijímá jako poslední argument ještě jeden `Callable`, úloha předá
svůj callable pro zrušení:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Varianty s vázanými argumenty přidávají dodané argumenty na začátek:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Signály

Úloha navázaná na signál se dokončí při dalším vyslání. Jejím výsledkem je
`Array` argumentů signálu:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Filtrované varianty čekají na odpovídající vyslání:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* Velikost filtru musí odpovídat počtu argumentů signálu.
* `Task.SKIP` / `Cancel.SKIP` odpovídá jakékoli hodnotě daného argumentu.
* Bez filtrů vyhrává první vyslání.

<a id="delay-and-frame-boundaries"></a>

### Zpoždění a hranice snímků

| Tovární metoda | Dokončí se | Výsledek |
| --- | --- | --- |
| `Task.delay(t)` | Po `t` sekundách | `t` |
| `Task.defer()` | Na konci aktuální fronty odložených volání | `null` |
| `Task.defer_idle_frame()` | Na začátku dalšího idle snímku | process delta |
| `Task.defer_idle()` | Na konci dalšího idle snímku | process delta |
| `Task.defer_physics_frame()` | Na začátku dalšího fyzikálního snímku | physics delta |
| `Task.defer_physics()` | Na konci dalšího fyzikálního snímku | physics delta |

`Task.delay` se záporným časovým limitem vrací zrušenou úlohu; nula se dokončí
okamžitě s `0.0`. `ignore_pause` a `ignore_time_scale` se předávají
podkladovému `SceneTreeTimer`.

<a id="resource-loads-and-http"></a>

### Načítání zdrojů a HTTP

`Task.load` používá pracovní vlákno a dokončí se načteným zdrojem.
`Task.http_*` používá `HTTPRequest` a dokončí se slovníkem výsledku:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Obě se při selhání zruší. Chybové stavové kódy HTTP, například `404`, se přesto
dokončí s tělem odpovědi; úlohu zruší pouze selhání požadavku a vypršení
časového limitu.

<a id="composition-semantics"></a>

## Sémantika skládání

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

Dokončí se, když se **všechny** vstupy dokončí. Výsledkem je `Array` v pořadí
vstupů. Zruší se, když se zruší kterýkoli vstup. Prázdný vstup se dokončí s `[]`.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Dokončí se, když jsou **všechny** vstupy vyřízené, ať už dokončené, nebo
zrušené. Výsledkem je `Array` objektů `Task`. Prázdný vstup se dokončí s `[]`.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Dokončí se výsledkem **prvního dokončeného** vstupu. Zruší se, když se zruší
všechny vstupy. Prázdný vstup se zruší okamžitě.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Dokončí se, když se **kterýkoli** vstup vyřídí, včetně zrušeného vstupu.
Výsledkem je vyřízený vstup jako `Task`, nikoli jeho surová hodnota. Prázdný
vstup zůstane navždy ve stavu pending.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Rozdíl oproti `any`: `any` čeká na **dokončenou** hodnotu a ignoruje zrušené
vstupy, dokud se všechny nezruší; `race` přijme první **vyřízený** vstup, i
kdyby byl zrušený.

<a id="count-and-index"></a>

### count a index

`count` se dokončí s počtem dokončených vstupů poté, co se vyřídí všechny
vstupy. `index` se dokončí s indexem prvního dokončeného vstupu počítaným od
nuly a zruší se, pokud se zruší všechny vstupy.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Shrnutí prázdného vstupu

| Tovární metoda | Chování při prázdném vstupu |
| --- | --- |
| `all` | dokončí se s `[]` |
| `all_settled` | dokončí se s `[]` |
| `any` | zrušeno |
| `race` | navždy čeká |
| `count` | dokončí se s `0` |
| `index` | zrušeno |
| `Cancel.merged` | okamžitě požadováno |

<a id="init-normalization"></a>

## Normalizace INIT

`Task.from(...)` normalizuje své argumenty podle této priority. Nižší řádky mají
nižší prioritu.

| INIT | Zpracování |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name`, pokud metoda existuje, jinak `from_filtered_signal_name`, pokud signál existuje |
| `Object, String` | `from_method_name`, pokud metoda existuje, jinak `from_signal_name`, pokud signál existuje |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | obalí úlohu; již zrušená úloha se stane zrušenou |
| `Object` | `from_method_name(object, &"wait")`, pokud má `wait()`, jinak `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Prostá hodnota | `completed(value)` |

`Task.then(...)` používá stejný princip, ale směruje na odpovídající metody
`then_*`.

`Cancel.from(...)` má vlastní normalizaci:

| INIT | Zpracování |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | obalí jej; již požadovaný cancel se stane požadovaným |
| `Object` | `from_signal_name(object, &"completed")` |
| Prázdné | `canceled()` |
| Cokoli jiného | požadovaný cancel (a chybová zpráva) |

<a id="monitoring-and-deadlocks"></a>

## Monitorování a uváznutí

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

Vlastní úlohy a cancely, které mohou čekat navěky, by měly být odvozeny od
`MonitoredCustomTask` / `MonitoredCustomCancel` a implementovat
`is_indefinitely_pending()`.

Doplněk kontroluje čekající monitorované objekty jednou za snímek. Uváznutí se
potvrdí až poté, co `is_indefinitely_pending()` vrátí `true` při
`godot_task/monitor/confirm_frames` po sobě jdoucích kontrolách (výchozí
hodnota `2`). Když se potvrdí:

* monitorovaná úloha se zruší prostřednictvím `release_cancel()`;
* monitorovaný cancel se pomocí `request()` označí jako požadovaný.

Po detekci může monitor ve stejném snímku provést až
`godot_task/monitor/max_recursion` následných kontrolních průchodů, aby vyřídil
úlohy, které závisejí na uváznuté úloze.

Monitorování se řídí nastaveními projektu `godot_task/monitor/*`. Je to
záchranná síť pro chyby, nikoli běžný mechanismus řízení toku.

<a id="errors-and-debug-settings"></a>

## Chyby a nastavení ladění

Tovární metody validují své vstupy. Při chybě vypíší zprávu doplňku (pokud není
povoleno `godot_task/debug/suppress_error_message`) a místo vyhození výjimky
vrátí zrušenou úlohu/cancel.

Přísná validace metod a signálů může předčasně odmítnout signatury:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Interní třídy

Třídy a soubory, jejichž názvy začínají podtržítkem (například `_Autoload.gd`,
`_Completed.gd`, `_From*.gd`), jsou implementační detaily. Používejte místo nich
veřejné tovární metody a bázové třídy pro rozšíření.
