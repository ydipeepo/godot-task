[Takaisin dokumentaatiohakemistoon](index.md)

<a id="task-reference"></a>

# Task-viite

`Task` on `Awaitable`, joka edustaa tulevaisuudessa määräytyvää arvoa ja siihen
liittyvää yhteistoiminnallista peruutuslähdettä. Katso tilamalli kohdasta
[Käsitteet](concepts.md).

```gdscript
var result: Variant = await task.wait(cancel)
```

Kun `wait()` palauttaa, tehtävä on aina valmistunut tai peruutettu. Valmistunut
tehtävä palauttaa tuloksensa; peruutettu tehtävä palauttaa `null`.

<a id="constants"></a>

## Vakiot

| Vakio | Tarkoitus |
| --- | --- |
| `Task.STATE_PENDING` | Odottava, ei odottajia. |
| `Task.STATE_PENDING_WITH_WAITERS` | Odottava, vähintään yksi odottaja. |
| `Task.STATE_COMPLETED` | Valmistunut; tulos saatavilla. |
| `Task.STATE_CANCELED` | Peruutettu; ei tulosta. |
| `Task.SKIP` | Yleismerkki suodatetuille signaaliargumenteille. |

<a id="method-index"></a>

## Metodihakemisto

| Metodi | Palauttaa | Tyypillinen käyttötapaus |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Kääri tunnettu arvo. |
| [canceled](#taskcanceled) | `Task` | Edusta epäonnistumista tai välitöntä peruutusta. |
| [never](#tasknever) | `Task` | Pidä haara odottavana, kunnes peruutus saapuu. |
| [with_operators](#taskwith_operators) | `Array` | Toimi siltana takaisinkutsulle/manuaaliselle valmistumiselle. |
| [from_method_name](#taskfrom_method_name) | `Task` | Odota metodia tai korutiinia nimen perusteella. |
| [from_method](#taskfrom_method) | `Task` | Odota `Callable`-oliota tai lambdaa. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Odota nimettyä metodia kiinteillä argumenteilla. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Sama, argumentit taulukossa. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Odota kutsuttavaa kiinteillä argumenteilla. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Sama, argumentit taulukossa. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Odota nimettyä signaalia. |
| [from_signal](#taskfrom_signal) | `Task` | Odota `Signal`-arvoa. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Odota vastaavaa signaalin lähetystä. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Sama, suodatin taulukossa. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Odota vastaavaa `Signal`-oliota. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Sama, suodatin taulukossa. |
| [from](#taskfrom) | `Task` | Normalisoi dynaaminen INIT-arvo. |
| [from_v](#taskfrom_v) | `Task` | Sama, INIT taulukossa. |
| [then_method_name](#taskthen_method_name) | `Task` | Jatka nimetyllä metodilla. |
| [then_method](#taskthen_method) | `Task` | Jatka kutsuttavalla. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Jatka sidotulla nimetyllä metodilla. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Sama, argumentit taulukossa. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Jatka sidotulla kutsuttavalla. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Sama, argumentit taulukossa. |
| [then](#taskthen) | `Task` | Normalisoi dynaaminen jatkotoiminto. |
| [then_v](#taskthen_v) | `Task` | Sama, jatkotoiminto taulukossa. |
| [all](#taskall) | `Task` | Odota kaikkia tuloksia. |
| [all_v](#taskall_v) | `Task` | Sama, taulukkomuodossa. |
| [all_settled](#taskall_settled) | `Task` | Odota kaikkia lopputuloksia. |
| [all_settled_v](#taskall_settled_v) | `Task` | Sama, taulukkomuodossa. |
| [any](#taskany) | `Task` | Odota ensimmäistä valmistunutta tulosta. |
| [any_v](#taskany_v) | `Task` | Sama, taulukkomuodossa. |
| [race](#taskrace) | `Task` | Odota ensimmäistä ratkennutta tehtävää. |
| [race_v](#taskrace_v) | `Task` | Sama, taulukkomuodossa. |
| [count](#taskcount) | `Task` | Laske valmistuneet syötteet. |
| [count_v](#taskcount_v) | `Task` | Sama, taulukkomuodossa. |
| [index](#taskindex) | `Task` | Ensimmäisen valmistuneen syötteen indeksi. |
| [index_v](#taskindex_v) | `Task` | Sama, taulukkomuodossa. |
| [delay](#taskdelay) | `Task` | Nuku tietty määrä sekunteja. |
| [defer](#taskdefer) | `Task` | Jatka lykätyn jonon lopussa. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Jatka seuraavan idle-kehyksen alussa. |
| [defer_idle](#taskdefer_idle) | `Task` | Jatka seuraavan idle-kehyksen lopussa. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Jatka seuraavan fysiikkakehyksen alussa. |
| [defer_physics](#taskdefer_physics) | `Task` | Jatka seuraavan fysiikkakehyksen lopussa. |
| [unwrap](#taskunwrap) | `Task` | Tasoita sisäkkäiset awaitable-tulokset. |
| [load](#taskload) | `Task` | Lataa resurssi työskentelysäikeessä. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | Odota `all_v`-metodia yhdellä kutsulla. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | Odota `all_settled_v`-metodia yhdellä kutsulla. |
| [wait_any_v](#taskwait_any_v) | `Variant` | Odota `any_v`-metodia yhdellä kutsulla. |
| [wait_race_v](#taskwait_race_v) | `Variant` | Odota `race_v`-metodia yhdellä kutsulla. |
| [wait_count_v](#taskwait_count_v) | `Variant` | Odota `count_v`-metodia yhdellä kutsulla. |
| [wait_index_v](#taskwait_index_v) | `Variant` | Odota `index_v`-metodia yhdellä kutsulla. |
| [wait_delay](#taskwait_delay) | `Variant` | Odota `delay`-metodia yhdellä kutsulla. |
| [wait_defer](#taskwait_defer) | `Variant` | Odota `defer`-metodia yhdellä kutsulla. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | Odota `defer_idle_frame`-metodia yhdellä kutsulla. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | Odota `defer_idle`-metodia yhdellä kutsulla. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | Odota `defer_physics_frame`-metodia yhdellä kutsulla. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | Odota `defer_physics`-metodia yhdellä kutsulla. |
| [wait](#taskwait) | `Variant` | Odota tätä tehtävää. |
| [is_pending](#taskis_pending) | `bool` | Testaa odottavaa tilaa. |
| [is_completed](#taskis_completed) | `bool` | Testaa valmistunutta tilaa. |
| [is_canceled](#taskis_canceled) | `bool` | Testaa peruutettua tilaa. |
| [get_state](#taskget_state) | `int` | Lue tarkka tilavakio. |
| [get_name](#taskget_name) | `StringName` | Lue debug-nimi. |

<a id="creation"></a>

## Luonti

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Luo jo valmistuneen tehtävän.

**Käyttötapaukset**

* Palauta synkroninen arvo funktiosta, joka muuten palauttaa `Task`-olion.
* Alusta `then`-ketju.
* Tarjoa oletusarvo tai varavaihtoehto.
* Kirjoita testejä, joiden ei tarvitse odottaa.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Luo jo peruutetun tehtävän. `wait()` palauttaa `null`.

**Käyttötapaukset**

* Edusta epäonnistunutta validointia tai ei-saatavilla olevaa operaatiota.
* Keskeytä ketju ennenaikaisesti.
* Testaa peruutuspolut.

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

Luo tehtävän, joka ei koskaan valmistu itsestään.

**Käyttötapaukset**

* Pidä haara odottavana, kunnes toinen lähde peruuttaa sen.
* Testaa aikakatkaisun ja peruutuksen toimintaa.
* Pidä paikkamerkkiä koostumuksessa.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Palauttaa `[task, complete: Callable, cancel: Callable]`.

**Käyttötapaukset**

* Kääri API, joka ilmoittaa valmistumisesta takaisinkutsun kautta.
* Anna editorityökalun valmistaa tehtävä manuaalisesti.
* Rakenna mukautettu tapahtumasilta ilman luokkaa.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Kutsu täsmälleen yhtä funktioista `complete` / `cancel` kerran.

<a id="methods-and-callables"></a>

## Metodit ja kutsuttavat

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Kutsuu nimettyä metodia ja käyttää sen paluuarvoa tuloksena. Metodi, jolla on yksi
ylimääräinen `Callable`-argumentti, vastaanottaa tehtävän peruutuskutsuttavan.

**Käyttötapaukset**

* Kääri olemassa oleva korutiini, kuten `load_level()`.
* Noudata yleistä `wait()`-metodin käytäntöä (oletusnimi).
* Muunna pitkään kestävä metodi koostettavaksi arvoksi.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Kutsuu `Callable`-oliota suoraan.

**Käyttötapaukset**

* Käytä suoraa lambdaa.
* Kääri muuttujaan tallennettu kutsuttava.
* Vältä olioviittauksen säilyttämistä, kun kutsuttava sisältää jo sellaisen.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Kutsuu nimettyä metodia argumenteilla, jotka lisätään eteen.

**Käyttötapaukset**

* Käytä uudelleen parametroitua metodia.
* Osittainen sovellus (`load("a")`, `load("b")`).
* Pidä kutsukohta lyhyenä koostumuksessa.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Ei-vararg-versio argumenttitaulukolle. Käytä sitä, kun argumentit rakennetaan
dynaamisesti.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Kutsuu kutsuttavaa argumenteilla, jotka lisätään eteen.

**Käyttötapaukset**

* Sido vastaanottaja ja argumentit lambdaan.
* Muunna yleinen kutsuttava operaatioksi, jolla ei ole argumentteja.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Ei-vararg-versio argumenttitaulukolle.

<a id="signals"></a>

## Signaalit

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Odottaa nimetyn signaalin seuraavaa lähetystä. Tulos on `Array`, joka sisältää
signaalin argumentit.

**Käyttötapaukset**

* Odota kertaluontoista ilmoitusta.
* Odota käyttöliittymän/animaation/äänen valmistumissignaalia.
* Noudata `completed`-signaalin käytäntöä (oletusnimi).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Odottaa `Signal`-arvoa.

**Käyttötapaukset**

* Kutsujalla on jo signaaliolio.
* Välitä signaali yleisen API:n kautta.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Odottaa signaalin lähetystä, jonka argumentit vastaavat suodatinta.

**Käyttötapaukset**

* Odota tiettyä entiteettitunnusta.
* Odota tiettyä tilasiirtymää.
* Ohita merkityksettömät lähetykset.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Ei-vararg-versio suodatintaulukolle.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Suodatettu versio, joka ottaa `Signal`-arvon.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Ei-vararg-versio suodatintaulukolle.

<a id="normalization"></a>

## Normalisointi

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Normalisoi dynaaminen INIT-arvo tehtäväksi. Katso
[INIT-taulukko](concepts.md#init-normalization).

**Käyttötapaukset**

* Rakenna yleinen API, joka hyväksyy arvon, kutsuttavan, signaalin tai tehtävän.
* Deserialisoi konfiguraatio tehtävälähteeksi.
* Tue liitännäisten tarjoamia tehtäväkuvauksia.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

`from`-metodin ei-vararg-versio.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Jatkotoiminnot

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Suorittaa nimetyn metodin, kun tämä tehtävä valmistuu.

**Käyttötapaukset**

* Sekventiaalinen putki: lataa → jäsennä → käytä.
* Jälkikäsittele tulos sisäkkäistämättä odotuksia.
* Pidä jokainen vaihe nimettynä metodina.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Jos tämä tehtävä peruutetaan, jatkotoimintoa ei kutsuta ja palautettu tehtävä
peruutetaan.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Suorittaa kutsuttavan, kun tämä tehtävä valmistuu.

**Käyttötapaukset**

* Suora muunnos.
* Muunna tulos toiseen muotoon.
* Käynnistä korutiini, joka tarvitsee edellisen tuloksen.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Suorittaa nimetyn metodin argumenteilla, jotka lisätään eteen, valmistumisen
jälkeen.

**Käyttötapaukset**

* Käytä uudelleen parametroitua jälkikäsittelymetodia.
* Välitä konfiguraatio seuraavalle vaiheelle.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Ei-vararg-versio argumenttitaulukolle.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Suorittaa kutsuttavan argumenteilla, jotka lisätään eteen, valmistumisen jälkeen.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Ei-vararg-versio argumenttitaulukolle.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Normalisoi dynaamisen jatkotoiminnon. Se hyväksyy arvon, tehtävän, olion, jolla on
`wait()`-metodi, kutsuttavan tai yhdistelmäkuvauksen.

**Käyttötapaukset**

* Rakenna putkia datasta.
* Jatka tavallisella arvolla, kun työtä ei tarvita.
* Ohjaa sopivalle `then_*`-versiolle.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

`then`-metodin ei-vararg-versio.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Kombinaattorit

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Odottaa kaikkien syötteiden valmistumista. Tulos: `Array`, jossa tulokset ovat
syötejärjestyksessä. Peruuntuu, kun mikä tahansa syöte peruuntuu. Tyhjä syöte
valmistuu arvolla `[]`.

**Käyttötapaukset**

* Suorita riippumaton työ rinnakkain.
* Lataa useita resursseja ennen kohtaukseen siirtymistä.
* Kerää tulokset useista palveluista.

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

`all`-metodin ei-vararg-versio.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Odottaa, että kaikki syötteet ratkeavat, riippumatta siitä, valmistuivatko vai
peruuntuivatko ne. Tulos: `Array`, jossa on `Task`-olioita. Ei koskaan peruunnu
syötteen vuoksi.

**Käyttötapaukset**

* Suorita kaikki siivous- tai validointivaiheet, vaikka jotkin epäonnistuisivat.
* Raportoi kunkin kohteen onnistuminen/epäonnistuminen.
* Tarkastele epäonnistumisia keskeyttämättä erää.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

`all_settled`-metodin ei-vararg-versio.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Valmistuu ensimmäisen **valmistuneen** syötteen tuloksella. Peruuntuu, kun kaikki
syötteet peruuntuvat. Tyhjä syöte peruuntuu.

**Käyttötapaukset**

* Ota nopein onnistunut vastaus.
* Kokeile useita peilipalvelimia tai välimuisteja.
* Odota yhtä useista vaihtoehtoisista signaaleista.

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

`any`-metodin ei-vararg-versio.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Valmistuu, kun ensimmäinen syöte **ratkeaa**, vaikka kyseinen syöte olisi
peruutettu. Tulos on ratkennut syöte `Task`-oliona. Tyhjä syöte pysyy odottavana
ikuisesti.

**Käyttötapaukset**

* Tunnista, mikä operaatio valmistui ensin, myös epäonnistuminen.
* Toteuta ensimmäisenä valmistuvan malli, jossa myös epäonnistuminen on tietoa.
* Yhdistä `Cancel.timeout`-toimintoon, kun odottava tyhjä kilpailu on rajattava.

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

`race`-metodin ei-vararg-versio.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Odottaa kaikkien syötteiden ratkeamista ja palauttaa valmistuneiden syötteiden
määrän.

**Käyttötapaukset**

* Raportoi, kuinka moni N operaatiosta onnistui.
* Pisteytä osittainen onnistuminen.
* Koosta erän tulokset säilyttämättä jokaista tehtävää.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

`count`-metodin ei-vararg-versio.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Valmistuu ensimmäisen valmistuneen syötteen nollapohjaisella indeksillä.
Peruuntuu, jos kaikki syötteet peruuntuvat. Tyhjä syöte peruuntuu.

**Käyttötapaukset**

* Tiedä, mikä vaihtoehto onnistui.
* Valitse sopiva resurssi tai päätepiste sijainnin perusteella.
* Diagnosoi, mikä signaali laukesi ensin.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

`index`-metodin ei-vararg-versio.

<a id="timing"></a>

## Ajoitus

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Odottaa `timeout` sekuntia. Tulos on `timeout`. Negatiiviset aikakatkaisut
peruuttavat; nolla valmistuu välittömästi arvolla `0.0`.

**Käyttötapaukset**

* Tahdistus: jäähdytykset, animaatioviiveet, uudelleenyrityksen viive.
* Tarjoa varavaihtoehto aikakatkaisun jälkeen `Task.any`-metodilla.
* Peruuta odotettu tehtävä itse `Cancel.timeout`-toiminnolla.
* Viive ennen putken jatkamista.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Valmistuu nykyisen lykätyn kutsujonon lopussa. Tulos: `null`.

**Käyttötapaukset**

* Anna nykyisen signaalin/takaisinkutsun päättyä ennen jatkamista.
* Vältä konttiin uudelleen menemistä sen muokkauksen aikana.
* Jaa pitkä synkroninen silmukka vuoroihin.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Valmistuu seuraavan idle-kehyksen alussa. Tulos: prosessin delta.

**Käyttötapaukset**

* Odota yhtä renderöityä kehystä.
* Synkronoi `_process`-ohjattujen visuaalien kanssa.
* Ajoitusmittaukset testeissä.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Valmistuu seuraavan idle-kehyksen lopussa. Tulos: prosessin delta.

**Käyttötapaukset**

* Odota, kunnes kehyksen kaikki idle-käsittely on suoritettu.
* Lykkää työ, kunnes asettelu-/animaatiopäivitykset ovat vakiintuneet.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Valmistuu seuraavan fysiikkakehyksen alussa. Tulos: fysiikan delta.

**Käyttötapaukset**

* Synkronoi fysiikan käsittelyn kanssa.
* Mittaa fysiikkakehyksen ajoitusta.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Valmistuu seuraavan fysiikkakehyksen lopussa. Tulos: fysiikan delta.

**Käyttötapaukset**

* Odota fysiikan ratkaisua ennen jatkamista.
* Lykkää muutokset fysiikan takaisinkutsujen jälkeen.

<a id="results"></a>

## Tulokset

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Purkaa sisäkkäiset `Awaitable`-tulokset. `0` käärii nykyisen tehtävän
purkamatta; negatiivinen syvyys peruuttaa.

**Käyttötapaukset**

* Metodi palauttaa `Task`-olion ja kutsuja haluaa sen arvon.
* Tasoita sisäkkäiset koostumukset.
* Normalisoi heterogeeninen API.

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

Lataa resurssin työskentelysäikeessä. Valmistuu resurssilla tai peruuntuu virheen
sattuessa.

**Käyttötapaukset**

* Lataa kohtauksia/resursseja estämättä pääsäiettä.
* Lataa useita resursseja rinnakkain `all`-metodilla.
* Esilataa resurssit ennen siirtymää.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

HTTP-tehdasmetodit jakavat saman tulosmuodon:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Negatiivinen aikakatkaisu peruuttaa; `0` tarkoittaa, ettei aikakatkaisua ole.
Virhetilakoodit, kuten `404`, valmistuvat silti vastauksella; vain pyyntövirheet
ja aikakatkaisut peruuttavat.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Käyttötapaukset:** hae JSON/API-dataa, kysy päätepistettä säännöllisesti, lataa tiedosto.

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

**Käyttötapaukset:** tarkista, onko resurssi olemassa, lue otsakkeet lataamatta
runkoa.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Käyttötapaukset:** lähetä lomake, luo resurssi, lähetä JSON (`body` merkkijonona).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Käyttötapaukset:** korvaa resurssi, lataa kokonainen dokumentti.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Käyttötapaukset:** poista resurssi, lähetä runko poistopyynnön mukana.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Käyttötapaukset:** selvitä sallitut metodit (CORS-tyylinen esitarkistus), tarkastele API:n
ominaisuuksia.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Käyttötapaukset:** päivitä resurssi osittain, lähetä minimaalinen muutosdokumentti.

<a id="wait-helpers"></a>

## Odotuksen apufunktiot

Nämä luovat tehtävän ja odottavat sitä yhdellä kutsulla. Jokainen hyväksyy
valinnaisen `cancel: Cancel` -argumentin viimeisenä. Käytä niitä, kun sinun ei
tarvitse tarkastella tehtävää jälkeenpäin; luo tehtävä eksplisiittisesti, kun
tarvitset `is_completed()` / `is_canceled()`.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Odota `all_v`-metodia. Palauttaa tulostaulukon tai `null`, jos peruutettiin.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Odota `all_settled_v`-metodia. Palauttaa tehtävätaulukon tai `null`, jos
peruutettiin.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Odota `any_v`-metodia. Palauttaa ensimmäisen valmistuneen tuloksen tai `null`, jos
peruutettiin.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Odota `race_v`-metodia. Palauttaa ensimmäisen ratkenneen tehtävän tai `null`, jos
ulompi odotus peruutetaan.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Odota `count_v`-metodia. Palauttaa valmistuneiden määrän tai `null`, jos
peruutettiin.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Odota `index_v`-metodia. Palauttaa ensimmäisen valmistuneen indeksin tai `null`,
jos peruutettiin.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Odota `delay`-metodia. Palauttaa viiveen arvon tai `null`, jos peruutettiin.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Odota `defer`-metodia. Palauttaa `null` riippumatta siitä, valmistuiko vai
peruutettiinko; käytä suoraan `Task.defer()`-metodia, jos sinun on erotettava ne.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Odota `defer_idle_frame`-metodia. Palauttaa prosessin deltan tai `null`, jos
peruutettiin.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Odota `defer_idle`-metodia. Palauttaa prosessin deltan tai `null`, jos
peruutettiin.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Odota `defer_physics_frame`-metodia. Palauttaa fysiikan deltan tai `null`, jos
peruutettiin.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Odota `defer_physics`-metodia. Palauttaa fysiikan deltan tai `null`, jos
peruutettiin.

<a id="inspection"></a>

## Tarkastelu

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Odottaa, kunnes tehtävä ratkeaa. Palauttaa tuloksen tai `null`, jos peruutettiin.

**Käyttötapaukset**

* Lue signaalin/metodin tulos.
* Odota koostumuksen valmistumista.
* Käytä aikakatkaisua tai ulkoista peruutusta.

Täytyy käyttää `await`-avainsanan kanssa. Jos tehtävä on jo ratkennut, se
palauttaa välittömästi.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true`, kun tehtävä ei ole valmistunut eikä peruutettu.

**Käyttötapaukset**

* Vältä päällekkäisen työn aloittamista.
* Päätä, tarvitseeko tehtävä vielä peruutuslähteen.
* Varmista alkutila testeissä.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true`, kun tulos on saatavilla.

**Käyttötapaukset**

* Erota valmistunut `null`-tulos peruutuksesta.
* Tarkista tehtävä heräämisen jälkeen.
* Validoi erän tulos.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true`, kun tehtävä peruutettiin.

**Käyttötapaukset**

* Raportoi aikakatkaisu/epäonnistuminen.
* Haarauta siivouslogiikka.
* Varmista peruutus testeissä.

### Task.get_state

```gdscript
func get_state() -> int
```

Palauttaa jonkin `Task.STATE_*`-vakioista.

**Käyttötapaukset**

* Lokitus ja diagnostiikka.
* Molempien odottavien tilojen erottaminen.
* Protokollakoodi, joka sarjallistaa tilan.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Palauttaa debug-nimen, kuten `&"Task.delay"`. Nimi ei ole yksilöllinen.

**Käyttötapaukset**

* Lokiviestit.
* Debugger-tunnisteet.
* Testien varmistukset.
