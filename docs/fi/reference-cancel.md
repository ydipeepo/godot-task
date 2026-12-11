[Back to documentation index](index.md)

<a id="cancel-reference"></a>

# Cancel-referenssi

`Cancel` on yksisuuntainen peruutuspyyntö. Se alkaa odottavana, muuttuu kerran
pyydetyksi eikä koskaan palaa odottavaksi.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

Katso peruutuksen semantiikkaa kohdasta [Käsitteet](concepts.md#cancellation).

<a id="members"></a>

## Jäsenet

### Cancel.SKIP

Jokerimerkkiarvo suodatettuja signaaliargumentteja varten.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Lähetetään täsmälleen kerran, kun peruutusta pyydetään. Suosi
`is_requested()`-metodia, kun pyyntö on saatettu jo tehdä.

**Käyttötapaukset**

* Suorita siivous välittömästi, kun peruutuslähde laukeaa.
* Päivitä käyttöliittymä (ota painike käyttöön tai poista se käytöstä).
* Yhdistä `Cancel` toiseen järjestelmään.

<a id="method-index"></a>

## Metodihakemisto

| Metodi | Palauttaa | Tyypillinen käyttötapaus |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Valmiiksi pyydetty lähde. |
| [with_operators](#cancelwith_operators) | `Array` | Manuaalinen/ulkoinen peruutus. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Peruuta, kun nimetty signaali laukeaa. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Peruuta, kun `Signal` laukeaa. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Peruuta osuvan signaalilähetyksen yhteydessä. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Sama, suodatin taulukossa. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Suodatettu variantti `Signal`-tyypille. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Sama, suodatin taulukossa. |
| [from](#cancelfrom) | `Cancel` | Normalisoi dynaaminen INIT-arvo. |
| [from_v](#cancelfrom_v) | `Cancel` | Sama, INIT-taulukon kanssa. |
| [timeout](#canceltimeout) | `Cancel` | Määräaika. |
| [deferred](#canceldeferred) | `Cancel` | Peruuta nykyisen kehyksen lopussa. |
| [merged](#cancelmerged) | `Cancel` | Yhdistä peruutuslähteet. |
| [merged_v](#cancelmerged_v) | `Cancel` | Sama, taulukon kanssa. |
| [is_requested](#cancelis_requested) | `bool` | Lue peruutustila. |
| [get_name](#cancelget_name) | `StringName` | Virheenkorjausnimi. |

<a id="creation"></a>

## Luonti

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Luo valmiiksi pyydetyn peruutuksen.

**Käyttötapaukset**

* Edusta välitöntä keskeytystä.
* Ohita metodin suoritus ja palauta `Cancel` välittömästi.
* Testaa peruutuspolut.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Palauttaa `[cancel, request: Callable]`.

**Käyttötapaukset**

* Välitä ei-signaalitapahtuma (metodikutsu, käyttöliittymätoiminto) eteenpäin.
* Anna editorityökalun pyytää peruutusta manuaalisesti.
* Rakenna mukautettu peruutus ilman luokkaa.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Kutsu `request` kerran. Myöhemmät kutsut jätetään huomiotta.

<a id="signal-sources"></a>

## Signaalilähteet

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Pyytää peruutusta, kun nimetty signaali laukeaa.

**Käyttötapaukset**

* Peruuta tehtävä, kun solmu poistuu puusta tai dialogi sulkeutuu.
* Käytä olemassa olevaa `completed`-signaalia (oletusnimi).
* Sido pitkäkestoinen odotus elinkaarisignaaliin.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Pyytää peruutusta, kun `Signal` laukeaa.

**Käyttötapaukset**

* Kutsujalla on jo signaaliobjekti.
* Välitä signaali yleisen API:n kautta.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Pyytää peruutusta osuvan signaalilähetyksen yhteydessä.

**Käyttötapaukset**

* Peruuta vain, kun tietty kohde poistetaan.
* Jätä huomiotta tilamuutokset, jotka eivät liity asiaan.
* Suodata id:n perusteella ja käytä `Cancel.SKIP`-arvoa muille.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Ei-vararg-variantti suodatintaulukolle.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Suodatettu variantti, joka ottaa `Signal`-arvon.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Ei-vararg-variantti suodatintaulukolle.

<a id="normalization"></a>

## Normalisointi

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Normalisoi dynaamisen INIT-arvon peruutukseksi. Katso
[Cancel INIT -taulukko](concepts.md#init-normalization).

**Käyttötapaukset**

* Rakenna yleinen peruutus-API.
* Hyväksy signaali, objekti, peruutus tai tehtäväkuvaus.
* Tue liitännäisten tarjoamia peruutuslähteitä.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Ei-vararg-variantti. Anna argumenttitaulukko, jonka `from` olisi vastaanottanut:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Ajoitus ja koostaminen

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Pyytää peruutusta `timeout_` sekunnin kuluttua. Arvo `0` tai pienempi pyytää
peruutuksen välittömästi.

**Käyttötapaukset**

* Rajoita verkkopyyntöä tai pitkää odotusta.
* Toteuta uudelleenyrityksen määräaika.
* Varaudu jumiin jäävään mukautettuun tehtävään.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Pyytää peruutusta nykyisen kehyksen lopussa.

**Käyttötapaukset**

* Peruuta, kun nykyinen takaisinkutsu on päättynyt.
* Vältä peruuttamista, kun säilöä muokataan.
* Testaa "peruuta yhden kierroksen jälkeen" -toimintaa.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Pyytää peruutusta, kun mikä tahansa syöte pyytää sitä. Tyhjä `merged()` on jo pyydetty.

**Käyttötapaukset**

* Yhdistä aikakatkaisu, käyttöliittymän peruutuspainike ja elinkaarisignaali.
* Anna useiden järjestelmien pysäyttää sama tehtävä.
* Keskitä näytön peruutuslähteet.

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

Ei-vararg-variantti INIT-arvojen taulukolle.

<a id="inspection"></a>

## Tarkastelu

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true`, kun peruutusta on pyydetty. Ei koskaan palaa arvoon `false`.

**Käyttötapaukset**

* Tarkista, onko siivous jo suoritettu.
* Vältä uuden työn ajoittamista peruutuksen jälkeen.
* Varmista tila testeissä.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Palauttaa virheenkorjausnimen, kuten `&"Cancel.timeout"`. Nimi ei ole yksilöllinen.

**Käyttötapaukset**

* Lokitus.
* Virheenkorjaimen tunnisteet.
* Testiväitteet.
