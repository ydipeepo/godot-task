[Takaisin dokumentaation hakemistoon](index.md)

<a id="concepts"></a>

# Käsitteet

Tämä sivu selittää API:n taustalla olevan mallin. Metodikohtaiset tiedot ovat kohdissa
[Task-viite](reference-task.md) ja [Cancel-viite](reference-cancel.md).

## Awaitable

`Awaitable` on minimaalinen rajapinta:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` täytyy kutsua `await`-avainsanalla. Se palauttaa:

* tuloksen, kun operaatio **valmistui**;
* `null`, kun operaatio **peruutettiin**.

`Task` on pääasiallinen toteutus. Älä toteuta `Awaitable`-rajapintaa suoraan; peri sen sijaan
[CustomTask](reference-custom.md).

<a id="task-lifecycle"></a>

## Taskin elinkaari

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

`Task` on aina täsmälleen yhdessä tilassa:

| Vakio | Arvo | Merkitys | Päätöstila |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Ei tulosta vielä, yksikään kutsuja ei odota. | Ei |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Ei tulosta vielä, vähintään yksi kutsuja on `wait()`-kutsussa. | Ei |
| `Task.STATE_COMPLETED` | 2 | Tulos on saatavilla. | Kyllä |
| `Task.STATE_CANCELED` | 3 | Tulosta ei ole. | Kyllä |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Kun tehtävä on valmistunut tai peruutettu, se ei enää koskaan muutu. Kun
`await task.wait(...)` on suoritettu, tehtävä on aina joko valmistunut tai peruutettu.

<a id="reading-the-result"></a>

### Tuloksen lukeminen

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Valmistunut tehtävä voi palauttaa `null` täysin kelvollisesti. Kun `null` on kelvollinen tulos,
tarkista aina `is_completed()` / `is_canceled()` odottamisen jälkeen. Sama koskee funktiota
`all_settled()`, joka palauttaa `Task`-olioiden taulukon raakojen arvojen sijaan.

<a id="inspection"></a>

### Tarkastelu

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Käytä funktiota `is_pending()` sen sijaan, että vertailisit manuaalisesti molempiin odottaviin
vakioihin.

<a id="cancellation"></a>

## Peruutus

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

`Cancel` on yksisuuntainen pyyntö:

```text
pending -> requested (terminal)
```

Se on yhteistoiminnallinen. Tehtävä havaitsee `wait()`-funktiolle välitetyn peruutuksen:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Kun peruutuspyyntö pyytää peruutusta tehtävän ollessa odottava:

1. `wait()` palauttaa `null`.
2. Tehtävän tilaksi tulee `STATE_CANCELED`.
3. Tehtävän omistamat resurssit viimeistellään.

Jos tehtävä on jo valmistunut, jo pyydetyn peruutuksen välittäminen ei hylkää tulosta;
`wait()` palauttaa tallennetun tuloksen välittömästi.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### Peruutus kuuluu tehtävään, ei vain odottamiseen

Odottamisen peruuttaminen peruuttaa tehtävän. Tämä on tarkoituksellista: peruutettu `Task` on
ratkaistu arvo, jonka muut tehtävät voivat havaita. Se tarkoittaa myös, että tehtävää ei pitäisi
käyttää uudelleen sen odottamisen peruuttamisen jälkeen.

<a id="combining-cancellation-sources"></a>

### Peruutuslähteiden yhdistäminen

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

Tyhjä `Cancel.merged()` on jo pyydetty. `Cancel.merged(a, b)` pyydetään heti, kun mikä tahansa
syöte pyydetään.

<a id="propagating-cancellation-through-a-chain"></a>

### Peruutuksen välittäminen ketjussa

Kun tehtävä odottaa toista tehtävää ja sen pitäisi pysäyttää lapsitehtävä, kun ylätehtävä ratkeaa,
käytä funktiota `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Palautettu peruutus pyydetään, kun ylätehtävä valmistuu **tai** peruutetaan. Tämä estää orpojen
lapsitehtävien odotukset, kun yhdistelmästä tarvitaan vain yksi haara.

Mukautetussa tehtävässä, joka odottaa toista `CustomTask`-tehtävää, käytä `wait()`-funktion sijaan
funktioita `temporary_wait(self)` / `temporary_release(self)`. Katso
[Mukautetut tehtävät ja peruutukset](reference-custom.md).

<a id="task-sources"></a>

## Tehtävälähteet

<a id="completed-canceled-and-never"></a>

### Valmistunut, peruutettu ja ikuisesti odottava

| Tehdasfunktio | Tila | Tulos |
| --- | --- | --- |
| `Task.completed(value)` | Valmistunut | `value` |
| `Task.canceled()` | Peruutettu | `null` |
| `Task.never()` | Odottava | Ei koskaan valmistu ilman `Cancel`-peruutusta |
| `Task.with_operators()` | Odottava | Ratkaistaan palautetuilla kutsuttavilla |

`Task.with_operators()` palauttaa `[task, complete, cancel]`. Kutsu täsmälleen joko `complete`-
tai `cancel`-funktiota ja kutsu sitä vain kerran.

<a id="methods-and-coroutines"></a>

### Metodit ja korutiinit

`Task.from_method` / `from_method_name` kutsuvat metodia ja käyttävät sen paluuarvoa tuloksena.
Metodi voi olla korutiini (käytä sen sisällä `await`-avainsanaa).

Jos metodi hyväksyy yhden ylimääräisen `Callable`-argumentin viimeisenä argumenttinaan, tehtävä
välittää sille peruutuskutsuttavansa:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Sidotut variantit lisäävät annetut argumentit alkuun:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Signaalit

Signaaliin perustuva tehtävä valmistuu seuraavalla lähetyksellä. Sen tulos on signaaliargumenttien
`Array`:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Suodatetut variantit odottavat vastaavaa lähetystä:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* Suodattimen koon täytyy vastata signaalin argumenttien määrää.
* `Task.SKIP` / `Cancel.SKIP` vastaa kyseisen argumentin mitä tahansa arvoa.
* Ilman suodattimia ensimmäinen lähetys voittaa.

<a id="delay-and-frame-boundaries"></a>

### Viive ja kehysrajat

| Tehdasfunktio | Valmistuu | Tulos |
| --- | --- | --- |
| `Task.delay(t)` | `t` sekunnin jälkeen | `t` |
| `Task.defer()` | Nykyisen lykätyn jonon lopussa | `null` |
| `Task.defer_idle_frame()` | Seuraavan idle-kehyksen alussa | prosessin delta |
| `Task.defer_idle()` | Seuraavan idle-kehyksen lopussa | prosessin delta |
| `Task.defer_physics_frame()` | Seuraavan fysiikkakehyksen alussa | fysiikan delta |
| `Task.defer_physics()` | Seuraavan fysiikkakehyksen lopussa | fysiikan delta |

`Task.delay` negatiivisella aikakatkaisulla palauttaa peruutetun tehtävän; nolla valmistuu
välittömästi arvolla `0.0`. `ignore_pause` ja `ignore_time_scale` välitetään taustalla olevalle
`SceneTreeTimer`-oliolle.

<a id="resource-loads-and-http"></a>

### Resurssien lataukset ja HTTP

`Task.load` käyttää työsäiettä ja valmistuu ladatulla resurssilla. `Task.http_*` käyttää
`HTTPRequest`-oliota ja valmistuu tulosanakirjalla:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Molemmat peruutetaan epäonnistuessa. HTTP-virhetilakoodit, kuten `404`, valmistuvat silti
vastausrungolla; vain pyynnön epäonnistumiset ja aikakatkaisut peruuttavat tehtävän.

<a id="composition-semantics"></a>

## Yhdistämisen semantiikka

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

Valmistuu, kun **kaikki** syötteet valmistuvat. Tulos on `Array` syötejärjestyksessä. Peruutetaan,
kun mikä tahansa syöte peruutetaan. Tyhjä syöte valmistuu arvolla `[]`.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Valmistuu, kun **kaikki** syötteet on ratkaistu, riippumatta siitä, valmistuivatko vai
peruutettiinko ne. Tulos on `Task`-olioiden `Array`. Tyhjä syöte valmistuu arvolla `[]`.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Valmistuu **ensimmäisen valmistuneen** syötteen tuloksella. Peruutetaan, kun kaikki syötteet
peruutetaan. Tyhjä syöte peruutetaan välittömästi.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Valmistuu, kun **mikä tahansa** syöte ratkeaa, mukaan lukien peruutettu syöte. Tulos on ratkennut
syöte `Task`-oliona, ei sen raaka-arvo. Tyhjä syöte pysyy ikuisesti odottavana.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Ero `any`-funktioon: `any` odottaa **valmistunutta** arvoa ja jättää peruutetut syötteet
huomiotta, kunnes kaikki peruutetaan; `race` hyväksyy ensimmäisen **ratkenneen** syötteen, vaikka
se olisi peruutettu.

<a id="count-and-index"></a>

### count ja index

`count` valmistuu valmistuneiden syötteiden määrällä, kun kaikki syötteet ovat ratkenneet. `index`
valmistuu ensimmäisen valmistuneen syötteen nollapohjaisella indeksillä ja peruutetaan, jos kaikki
syötteet peruutetaan.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Tyhjän syötteen yhteenveto

| Tehdasfunktio | Tyhjän syötteen toiminta |
| --- | --- |
| `all` | valmistuu arvolla `[]` |
| `all_settled` | valmistuu arvolla `[]` |
| `any` | peruutetaan |
| `race` | odottaa ikuisesti |
| `count` | valmistuu arvolla `0` |
| `index` | peruutetaan |
| `Cancel.merged` | pyydetään välittömästi |

<a id="init-normalization"></a>

## INIT-normalisointi

`Task.from(...)` normalisoi argumenttinsa tällä prioriteetilla. Alemmilla riveillä on pienempi
prioriteetti.

| INIT | Kutsuttava metodi |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name`, jos metodi on olemassa; muuten `from_filtered_signal_name`, jos signaali on olemassa |
| `Object, String` | `from_method_name`, jos metodi on olemassa; muuten `from_signal_name`, jos signaali on olemassa |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | käärii tehtävän; jo peruutettu tehtävä muuttuu peruutetuksi |
| `Object` | `from_method_name(object, &"wait")`, jos sillä on `wait()`; muuten `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Tavallinen arvo | `completed(value)` |

`Task.then(...)` käyttää samaa ideaa mutta kohdistaa kutsun vastaaviin `then_*`-metodeihin.

`Cancel.from(...)`-funktiolla on oma normalisointinsa:

| INIT | Kutsuttava metodi |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | käärii sen; jo pyydetty peruutus muuttuu pyydetyksi |
| `Object` | `from_signal_name(object, &"completed")` |
| Tyhjä | `canceled()` |
| Kaikki muu | pyydetty peruutus (sekä virheilmoitus) |

<a id="monitoring-and-deadlocks"></a>

## Valvonta ja umpikujat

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

Mukautetut tehtävät ja peruutukset, jotka voivat odottaa ikuisesti, pitäisi periä luokista
`MonitoredCustomTask` / `MonitoredCustomCancel` ja toteuttaa `is_indefinitely_pending()`.

Lisäosa tarkistaa odottavat valvotut oliot kerran kehyksessä. Umpikuja vahvistetaan vasta, kun
`is_indefinitely_pending()` on palauttanut `true` `godot_task/monitor/confirm_frames` peräkkäisen
tarkistuksen ajan (oletus `2`). Kun umpikuja on vahvistettu:

* valvottu tehtävä peruutetaan `release_cancel()`-funktiolla;
* valvottu peruutus pyydetään `request()`-funktiolla.

Havaitsemisen jälkeen valvoja voi suorittaa samassa kehyksessä enintään
`godot_task/monitor/max_recursion` jälkitarkistuskierrosta ratkaistakseen tehtävät, jotka riippuvat
umpikujaan joutuneesta tehtävästä.

Valvontaa ohjataan `godot_task/monitor/*` -projektiasetuksilla. Se on turvaverkko bugeja varten, ei
tavallinen ohjausvirtamekanismi.

<a id="errors-and-debug-settings"></a>

## Virheet ja debug-asetukset

Tehdasfunktiot validoivat syötteensä. Virheen sattuessa ne tulostavat lisäosan viestin (ellei
`godot_task/debug/suppress_error_message` ole käytössä) ja palauttavat peruutetun
tehtävän/peruutuksen heittämisen sijaan.

Tiukka metodien ja signaalien validointi voi hylätä allekirjoitukset varhaisessa vaiheessa:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Sisäiset luokat

Luokat ja tiedostot, joiden nimet alkavat alaviivalla (esimerkiksi `_Autoload.gd`, `_Completed.gd`,
`_From*.gd`), ovat toteutuksen yksityiskohtia. Käytä sen sijaan julkisia tehdasfunktioita ja
laajennusperustoja.
