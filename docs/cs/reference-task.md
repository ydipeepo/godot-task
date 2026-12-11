[Zpět na index dokumentace](index.md)

<a id="task-reference"></a>

# Referenční příručka Task

`Task` je `Awaitable`, který představuje hodnotu určenou v budoucnosti s
kooperativním zdrojem zrušení. Model stavů najdete v části [Koncepty](concepts.md).

```gdscript
var result: Variant = await task.wait(cancel)
```

Po návratu z `wait()` je úloha vždy dokončená nebo zrušená. Dokončená úloha
vrací svůj výsledek; zrušená úloha vrací `null`.

<a id="constants"></a>

## Konstanty

| Konstanta | Účel |
| --- | --- |
| `Task.STATE_PENDING` | Čeká, bez čekatelů. |
| `Task.STATE_PENDING_WITH_WAITERS` | Čeká, alespoň jeden čekatel. |
| `Task.STATE_COMPLETED` | Dokončeno; výsledek je k dispozici. |
| `Task.STATE_CANCELED` | Zrušeno; bez výsledku. |
| `Task.SKIP` | Zástupný znak pro filtrované argumenty signálu. |

<a id="method-index"></a>

## Index metod

| Metoda | Vrací | Typické použití |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Obalí známou hodnotu. |
| [canceled](#taskcanceled) | `Task` | Představuje selhání nebo okamžité zrušení. |
| [never](#tasknever) | `Task` | Udržuje větev čekající, dokud nepřijde zrušení. |
| [with_operators](#taskwith_operators) | `Array` | Propojení dokončení přes callback nebo ručně. |
| [from_method_name](#taskfrom_method_name) | `Task` | Čeká na metodu nebo korutinu podle názvu. |
| [from_method](#taskfrom_method) | `Task` | Čeká na `Callable` nebo lambdu. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Čeká na pojmenovanou metodu s pevnými argumenty. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Totéž s argumenty v poli. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Čeká na volatelný objekt s pevnými argumenty. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Totéž s argumenty v poli. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Čeká na pojmenovaný signál. |
| [from_signal](#taskfrom_signal) | `Task` | Čeká na hodnotu `Signal`. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Čeká na odpovídající emisi signálu. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Totéž s filtrem v poli. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Čeká na odpovídající `Signal`. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Totéž s filtrem v poli. |
| [from](#taskfrom) | `Task` | Normalizuje dynamickou hodnotu INIT. |
| [from_v](#taskfrom_v) | `Task` | Totéž s INIT v poli. |
| [then_method_name](#taskthen_method_name) | `Task` | Pokračuje pojmenovanou metodou. |
| [then_method](#taskthen_method) | `Task` | Pokračuje volatelným objektem. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Pokračuje svázanou pojmenovanou metodou. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Totéž s argumenty v poli. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Pokračuje svázaným volatelným objektem. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Totéž s argumenty v poli. |
| [then](#taskthen) | `Task` | Normalizuje dynamické pokračování. |
| [then_v](#taskthen_v) | `Task` | Totéž s pokračováním v poli. |
| [all](#taskall) | `Task` | Čeká na všechny výsledky. |
| [all_v](#taskall_v) | `Task` | Totéž s polem. |
| [all_settled](#taskall_settled) | `Task` | Čeká na všechna vyřízení. |
| [all_settled_v](#taskall_settled_v) | `Task` | Totéž s polem. |
| [any](#taskany) | `Task` | Čeká na první dokončený výsledek. |
| [any_v](#taskany_v) | `Task` | Totéž s polem. |
| [race](#taskrace) | `Task` | Čeká na první vyřízenou úlohu. |
| [race_v](#taskrace_v) | `Task` | Totéž s polem. |
| [count](#taskcount) | `Task` | Počítá dokončené vstupy. |
| [count_v](#taskcount_v) | `Task` | Totéž s polem. |
| [index](#taskindex) | `Task` | Index prvního dokončeného vstupu. |
| [index_v](#taskindex_v) | `Task` | Totéž s polem. |
| [delay](#taskdelay) | `Task` | Čeká zadaný počet sekund. |
| [defer](#taskdefer) | `Task` | Pokračuje na konci fronty odložených volání. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Pokračuje na začátku dalšího idle snímku. |
| [defer_idle](#taskdefer_idle) | `Task` | Pokračuje na konci dalšího idle snímku. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Pokračuje na začátku dalšího fyzikálního snímku. |
| [defer_physics](#taskdefer_physics) | `Task` | Pokračuje na konci dalšího fyzikálního snímku. |
| [unwrap](#taskunwrap) | `Task` | Zplošťuje vnořené awaitable výsledky. |
| [load](#taskload) | `Task` | Načte zdroj v pracovním vlákně. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | Čeká na `all_v` v jednom volání. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | Čeká na `all_settled_v` v jednom volání. |
| [wait_any_v](#taskwait_any_v) | `Variant` | Čeká na `any_v` v jednom volání. |
| [wait_race_v](#taskwait_race_v) | `Variant` | Čeká na `race_v` v jednom volání. |
| [wait_count_v](#taskwait_count_v) | `Variant` | Čeká na `count_v` v jednom volání. |
| [wait_index_v](#taskwait_index_v) | `Variant` | Čeká na `index_v` v jednom volání. |
| [wait_delay](#taskwait_delay) | `Variant` | Čeká na `delay` v jednom volání. |
| [wait_defer](#taskwait_defer) | `Variant` | Čeká na `defer` v jednom volání. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | Čeká na `defer_idle_frame` v jednom volání. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | Čeká na `defer_idle` v jednom volání. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | Čeká na `defer_physics_frame` v jednom volání. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | Čeká na `defer_physics` v jednom volání. |
| [wait](#taskwait) | `Variant` | Čeká na tuto úlohu. |
| [is_pending](#taskis_pending) | `bool` | Testuje stav čekání. |
| [is_completed](#taskis_completed) | `bool` | Testuje stav dokončení. |
| [is_canceled](#taskis_canceled) | `bool` | Testuje stav zrušení. |
| [get_state](#taskget_state) | `int` | Přečte přesnou konstantu stavu. |
| [get_name](#taskget_name) | `StringName` | Přečte ladicí název. |

<a id="creation"></a>

## Vytváření

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Vytvoří již dokončenou úlohu.

**Použití**

* Vrací synchronní hodnotu z funkce, která jinak vrací `Task`.
* Založí řetěz `then`.
* Poskytuje výchozí nebo náhradní hodnotu.
* Umožňuje psát testy, které nemusí čekat.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Vytvoří již zrušenou úlohu. `wait()` vrací `null`.

**Použití**

* Představuje neúspěšnou validaci nebo nedostupnou operaci.
* Zkratuje řetěz.
* Testuje cesty zrušení.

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

Vytvoří úlohu, která se nikdy sama nedokončí.

**Použití**

* Udržuje větev čekající, dokud ji jiný zdroj nezruší.
* Testuje chování při časovém limitu a zrušení.
* Drží zástupný slot v kompozici.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Vrací `[task, complete: Callable, cancel: Callable]`.

**Použití**

* Obalí API, které dokončení oznamuje pomocí callbacku.
* Umožňuje nástroji v editoru ručně dokončit úlohu.
* Vytváří vlastní most událostí bez třídy.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Zavolejte právě jeden z `complete` / `cancel`, a to jednou.

<a id="methods-and-callables"></a>

## Metody a volatitelné objekty

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Zavolá pojmenovanou metodu a její návratovou hodnotu použije jako výsledek.
Metoda s jedním dalším argumentem `Callable` obdrží volatelný objekt pro zrušení
úlohy.

**Použití**

* Obalí existující korutinu, například `load_level()`.
* Řídí se obvyklou konvencí metody `wait()` (výchozí název).
* Převádí dlouho běžící metodu na skládatelnou hodnotu.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Zavolá `Callable` přímo.

**Použití**

* Používá inline lambdu.
* Obalí volatelný objekt uložený v proměnné.
* Vyhnete se držení odkazu na objekt, když ho volatelný objekt již nese.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Zavolá pojmenovanou metodu s argumenty vloženými na začátek.

**Použití**

* Znovu používá parametrizovanou metodu.
* Částečná aplikace (`load("a")`, `load("b")`).
* Zkracuje volání v kompozici.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Nevarargová varianta pro pole argumentů. Použijte ji, když se argumenty sestavují
dynamicky.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Zavolá volatelný objekt s argumenty vloženými na začátek.

**Použití**

* Sváže příjemce a argumenty s lambdou.
* Převádí obecný volatelný objekt na operaci bez argumentů.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Nevarargová varianta pro pole argumentů.

<a id="signals"></a>

## Signály

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Čeká na další emisi pojmenovaného signálu. Výsledkem je `Array` argumentů
signálu.

**Použití**

* Čeká na jednorázové oznámení.
* Čeká na signál dokončení UI/animace/zvuku.
* Řídí se konvencí signálu `completed` (výchozí název).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Čeká na hodnotu `Signal`.

**Použití**

* Volající již má objekt signálu.
* Předává signál přes generické API.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Čeká na emisi signálu, jejíž argumenty odpovídají filtru.

**Použití**

* Čeká na konkrétní ID entity.
* Čeká na určitý přechod stavu.
* Ignoruje nesouvisející emise.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Nevarargová varianta pro pole filtru.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Filtrovaná varianta, která přebírá hodnotu `Signal`.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Nevarargová varianta pro pole filtru.

<a id="normalization"></a>

## Normalizace

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Normalizuje dynamickou hodnotu INIT na úlohu. Viz
[tabulka INIT](concepts.md#init-normalization).

**Použití**

* Vytváří generické API, které přijímá hodnotu, callable, signál nebo úlohu.
* Deserializuje konfiguraci na zdroj úlohy.
* Podporuje popisy úloh poskytované pluginy.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

Nevarargová varianta `from`.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Pokračování

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Spustí pojmenovanou metodu po dokončení této úlohy.

**Použití**

* Sekvenční pipeline: load → parse → apply.
* Dodatečně zpracuje výsledek bez vnořování await.
* Udržuje každý krok jako pojmenovanou metodu.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Pokud je tato úloha zrušena, pokračování se nezavolá a vrácená úloha bude
zrušena.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Spustí volatelný objekt po dokončení této úlohy.

**Použití**

* Inline transformace.
* Převádí výsledek do jiného tvaru.
* Spustí korutinu, která potřebuje předchozí výsledek.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Po dokončení spustí pojmenovanou metodu s argumenty vloženými na začátek.

**Použití**

* Znovu používá parametrizovanou metodu dodatečného zpracování.
* Předává konfiguraci dalšímu kroku.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Nevarargová varianta pro pole argumentů.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Po dokončení spustí volatelný objekt s argumenty vloženými na začátek.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Nevarargová varianta pro pole argumentů.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normalizuje dynamické pokračování. Přijímá hodnotu, úlohu, objekt s metodou
`wait()`, callable nebo složený popis.

**Použití**

* Sestavuje pipeline z dat.
* Pokračuje prostou hodnotou, když není potřeba žádná práce.
* Přesměruje na odpovídající variantu `then_*`.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

Nevarargová varianta `then`.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Kombinátory

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Čeká, až se dokončí všechny vstupy. Výsledek: `Array` výsledků v pořadí vstupů.
Zruší se, když se zruší kterýkoli vstup. Prázdný vstup se dokončí s `[]`.

**Použití**

* Spouští nezávislou práci paralelně.
* Načte několik zdrojů před vstupem do scény.
* Shromažďuje výsledky z více služeb.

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

Nevarargová varianta `all`.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Čeká, až se všechny vstupy vyřídí, ať už byly dokončeny, nebo zrušeny. Výsledek:
`Array` objektů `Task`. Nikdy se nezruší kvůli vstupu.

**Použití**

* Spustí všechny kroky čištění nebo validace, i když některé selžou.
* Hlásí úspěch/selhání pro každou položku.
* Zkontroluje selhání bez přerušení dávky.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Nevarargová varianta `all_settled`.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Dokončí se výsledkem prvního **dokončeného** vstupu. Zruší se, když se zruší
všechny vstupy. Prázdný vstup se zruší.

**Použití**

* Vezme nejrychlejší úspěšnou odpověď.
* Vyzkouší několik zrcadel nebo mezipamětí.
* Čeká na jeden z několika alternativních signálů.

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

Nevarargová varianta `any`.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Dokončí se, když se první vstup **vyřídí**, i když byl tento vstup zrušen.
Výsledkem je vyřízený vstup jako `Task`. Prázdný vstup zůstává navždy čekající.

**Použití**

* Zjistí, která operace skončila první, včetně selhání.
* Implementuje vzor „první dokončený“, kde je selhání také informací.
* Zkombinujte s `Cancel.timeout`, když je třeba omezit čekající prázdný race.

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

Nevarargová varianta `race`.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Čeká, až se všechny vstupy vyřídí, a vrátí počet dokončených vstupů.

**Použití**

* Hlásí, kolik z N operací uspělo.
* Vyhodnocuje částečný úspěch.
* Agreguje výsledky dávky bez uchovávání jednotlivých úloh.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

Nevarargová varianta `count`.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Dokončí se indexem prvního dokončeného vstupu počínaje nulou. Zruší se, pokud se
zruší všechny vstupy. Prázdný vstup se zruší.

**Použití**

* Zjistí, která alternativa uspěla.
* Vybere odpovídající zdroj nebo endpoint podle pozice.
* Diagnostikuje, který signál se spustil první.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Nevarargová varianta `index`.

<a id="timing"></a>

## Časování

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Čeká `timeout` sekund. Výsledkem je `timeout`. Záporné časové limity se zruší;
nula se okamžitě dokončí s `0.0`.

**Použití**

* Tempo: cooldowny, zpoždění animací, zpoždění mezi opakováními.
* Poskytne náhradní hodnotu po časovém limitu pomocí `Task.any`.
* Zruší samotnou čekanou úlohu pomocí `Cancel.timeout`.
* Zpoždění před pokračováním pipeline.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Dokončí se na konci aktuální fronty odložených volání. Výsledek: `null`.

**Použití**

* Nechá aktuální signál/callback dokončit, než bude pokračovat.
* Vyhne se opětovnému vstupu do kontejneru během jeho úpravy.
* Rozdělí dlouhou synchronní smyčku na jednotlivé tahy.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Dokončí se na začátku dalšího idle snímku. Výsledek: delta procesu.

**Použití**

* Čeká na jeden vykreslený snímek.
* Synchronizuje s vizuály řízenými `_process`.
* Měření časování v testech.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Dokončí se na konci dalšího idle snímku. Výsledek: delta procesu.

**Použití**

* Čeká, až se dokončí veškeré idle zpracování pro daný snímek.
* Odloží práci, dokud se neustálí aktualizace rozvržení/animací.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Dokončí se na začátku dalšího fyzikálního snímku. Výsledek: fyzikální delta.

**Použití**

* Synchronizuje s fyzikálním zpracováním.
* Měří časování fyzikálního snímku.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Dokončí se na konci dalšího fyzikálního snímku. Výsledek: fyzikální delta.

**Použití**

* Čeká na vyřešení fyziky, než bude pokračovat.
* Odloží změny až po fyzikálních callbackech.

<a id="results"></a>

## Výsledky

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Rozbalí vnořené výsledky `Awaitable`. `0` obalí aktuální úlohu bez rozbalení;
záporná hloubka se zruší.

**Použití**

* Metoda vrací `Task` a volající chce její hodnotu.
* Zplošťuje vnořené kompozice.
* Normalizuje heterogenní API.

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

Načte zdroj v pracovním vlákně. Dokončí se zdrojem nebo se při chybě zruší.

**Použití**

* Načítá scény/zdroje bez blokování hlavního vlákna.
* Načítá několik zdrojů paralelně pomocí `all`.
* Přednačte assety před přechodem.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

Továrny HTTP sdílejí stejný formát výsledku:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Záporný časový limit se zruší; `0` znamená bez časového limitu. Chybové stavové
kódy, například `404`, se stále dokončí s odpovědí; ruší se pouze selhání
požadavku a časové limity.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Použití:** načtení dat JSON/API, dotazování endpointu, stažení souboru.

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

**Použití:** ověření existence zdroje, čtení hlaviček bez stahování těla.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Použití:** odeslání formuláře, vytvoření zdroje, odeslání JSON (`body` jako
řetězec).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Použití:** nahrazení zdroje, nahrání celého dokumentu.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Použití:** odstranění zdroje, odeslání těla s požadavkem na smazání.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Použití:** zjištění povolených metod (preflight ve stylu CORS), kontrola
možností API.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Použití:** částečná aktualizace zdroje, odeslání dokumentu s minimální změnou.

<a id="wait-helpers"></a>

## Pomocné metody pro čekání

Tyto metody vytvoří úlohu a v jednom volání na ni počkají. Každá přijímá volitelný
poslední argument `cancel: Cancel`. Použijte je, když nepotřebujete úlohu později
zkoumat; vytvořte úlohu explicitně, když potřebujete `is_completed()` /
`is_canceled()`.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Čeká na `all_v`. Vrací pole výsledků nebo `null`, pokud bylo zrušeno.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Čeká na `all_settled_v`. Vrací pole úloh nebo `null`, pokud bylo zrušeno.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Čeká na `any_v`. Vrací první dokončený výsledek nebo `null`, pokud bylo zrušeno.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Čeká na `race_v`. Vrací první vyřízenou úlohu nebo `null`, pokud je vnější
čekání zrušeno.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Čeká na `count_v`. Vrací počet dokončených nebo `null`, pokud bylo zrušeno.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Čeká na `index_v`. Vrací index prvního dokončeného nebo `null`, pokud bylo
zrušeno.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Čeká na `delay`. Vrací hodnotu zpoždění nebo `null`, pokud bylo zrušeno.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Čeká na `defer`. Vrací `null` bez ohledu na to, zda se dokončilo nebo bylo
zrušeno; pokud potřebujete rozlišit, použijte přímo `Task.defer()`.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Čeká na `defer_idle_frame`. Vrací deltu procesu nebo `null`, pokud bylo zrušeno.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Čeká na `defer_idle`. Vrací deltu procesu nebo `null`, pokud bylo zrušeno.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Čeká na `defer_physics_frame`. Vrací fyzikální deltu nebo `null`, pokud bylo
zrušeno.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Čeká na `defer_physics`. Vrací fyzikální deltu nebo `null`, pokud bylo zrušeno.

<a id="inspection"></a>

## Inspekce

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Čeká, až se úloha vyřídí. Vrací výsledek nebo `null`, pokud byla zrušena.

**Použití**

* Přečte výsledek signálu/metody.
* Připojí se ke kompozici.
* Aplikuje časový limit nebo vnější zrušení.

Musí se používat s `await`. Pokud je úloha již vyřízená, vrátí se okamžitě.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true`, dokud není dokončená ani zrušená.

**Použití**

* Vyhne se spuštění duplicitní práce.
* Rozhodne, zda úloha ještě potřebuje zdroj zrušení.
* Ověří počáteční stav v testech.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true`, když je k dispozici výsledek.

**Použití**

* Rozliší dokončený výsledek `null` od zrušení.
* Zkontroluje úlohu po probuzení.
* Ověří výsledek dávky.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true`, když byla úloha zrušena.

**Použití**

* Hlásí časový limit/selhání.
* Větví logiku čištění.
* Ověří zrušení v testech.

### Task.get_state

```gdscript
func get_state() -> int
```

Vrací jednu z konstant `Task.STATE_*`.

**Použití**

* Protokolování a diagnostika.
* Rozlišení obou čekajících stavů.
* Protokolový kód, který serializuje stav.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Vrací ladicí název, například `&"Task.delay"`. Název není jedinečný.

**Použití**

* Zprávy protokolu.
* Popisky v debuggeru.
* Aserce v testech.
