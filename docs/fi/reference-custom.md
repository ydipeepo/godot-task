[Back to documentation index](index.md)

<a id="custom-tasks-and-cancels"></a>

# Mukautetut tehtävät ja peruutukset

Sisäänrakennetut tehtaat kattavat useimmat tapaukset. Kun ulkoinen tapahtuma tai resurssi tarvitsee oman tyyppinsä, periytä nämä luokat.

| Perusluokka | Käytä sitä, kun |
| --- | --- |
| `CustomTask` | Tarvitset mukautetun `Task`-toteutuksen. |
| `CustomCancel` | Tarvitset mukautetun peruutuslähteen. |
| `MonitoredCustomTask` | Mukautettu tehtävä voi lukkiutua, ja se pitäisi havaita. |
| `MonitoredCustomCancel` | Mukautettu peruutus voi juuttua, ja se pitäisi havaita. |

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

`CustomTask` toteuttaa `Task`-kirjanpidon. Sinun on annettava:

* debug-nimi, joka välitetään konstruktorille;
* tapahtuma, joka kutsuu `release_complete(result)`- tai `release_cancel()`-metodia;
* `finalize()`-siivous.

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

### Säännöt

* Kutsu `release_complete`- tai `release_cancel`-metodia **täsmälleen kerran**.
* `finalize()` kutsutaan täsmälleen kerran, kun tehtävä on ratkennut. Älä kutsu sitä itse.
* Irrota signaalit ja vapauta resurssit `finalize()`-metodissa.
* `CustomTask` alkaa odottavana. Se ei valmistu ennen kuin vapautat sen.
* Jos odotat toista `CustomTask`-tehtävää, käytä `temporary_wait`- / `temporary_release`-metodeja.
* Jos odotat tavallista `Task`-tehtävää, välitä `get_cascade_cancel()` peruutukseksi.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Palauttaa nimen, joka välitettiin `super(name)`-kutsulle. Toteuttaa `Task.get_name`-metodin.

**Käyttötapaukset:** lokit, debuggerin tunnisteet, testiassertiot.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Palauttaa `CustomTask`-luokan ylläpitämän tilan.

**Käyttötapaukset:** diagnostiikka ja lokitus, jotka tarvitsevat tarkan tilan.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Palauttaa jaetun peruutuksen, jota pyydetään, kun tämä tehtävä ratkeaa joko valmistumisen tai peruutuksen kautta.
Jos tehtävä on jo päättynyt, palautettu peruutus on jo pyydetty.

**Käyttötapaukset**

* Välitä se lapsitehtävälle `Task.wait(cancel)`-kutsussa, jotta lapsi pysähtyy, kun vanhempi ratkeaa.
* Estä orvoksi jäävät odotukset kombinaattoreissa ja mukautetuissa tehtävissä.
* Pysäytä taustatyö, kun vain vanhemman tulos on vielä tarpeen.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Älä pyydä palautettua peruutusta manuaalisesti.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Odottaa, kunnes `release_complete`- tai `release_cancel`-metodia kutsutaan. Peruutuspyyntö peruuttaa tämän tehtävän `release_cancel`-metodin kautta.

**Käyttötapaukset:** kutsujat odottavat mukautettua tehtävää täsmälleen kuten sisäänrakennettua tehtävää.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Tallentaa tuloksen, siirtyy valmistuneeksi ja herättää odottajat.

**Käyttötapaukset**

* Valmistu, kun ulkoinen toiminto onnistuu.
* Julkaise manuaalisen putken lopullinen arvo.
* Palauta arvo mukautetusta tapahtumasillasta.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Siirtyy peruutetuksi ja herättää odottajat. `wait()` palauttaa `null`.

**Käyttötapaukset**

* Merkitse ulkoinen toiminto epäonnistuneeksi.
* Keskeytä, kun vaadittu objekti katoaa.
* Toteuta mukautettu aikakatkaisu tai validointivirhe.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Odottaa toista `CustomTask`-tehtävää rekisteröimättä kutsujan peruutusta siihen. Välitä `self` parametrina `object`.

**Käyttötapaukset**

* Koosta mukautettuja tehtäviä häiritsemättä sisäisen tehtävän odottajia.
* Odota jaettua tehtävää useista mukautetuista tehtävistä.
* Vapauta tietty odottaja `temporary_release`-metodilla.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Jokainen kutsu on paritettava `temporary_release`-kutsun kanssa, tavallisesti `finalize()`-metodissa.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Vapauttaa `temporary_wait(object)`-kutsun luoman odotuksen. Ennen `temporary_wait`-kutsua tapahtuva vapautus muistetaan, joten odotus palautuu välittömästi.

**Käyttötapaukset**

* Peruuta riippuvuus peruuttamatta sisäistä tehtävää.
* Siivoa `finalize()`-metodissa.
* Anna tehtävän ratketa, kun siitä riippuvaisia tehtäviä hylätään.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Siivouskoukku, joka kutsutaan täsmälleen kerran, kun tehtävä ratkeaa.

**Käyttötapaukset**

* Irrota signaalit.
* Vapauta työsolmut/-ajastimet.
* Vapauta `temporary_wait`-viittaukset.

Älä kutsu sitä suoraan.

<a id="complete-example-signal-backed-custom-task"></a>

### Täydellinen esimerkki: signaaliin pohjautuva mukautettu tehtävä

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

### Täydellinen esimerkki: mukautettujen tehtävien koostaminen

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

`CustomCancel` toteuttaa `Cancel`-kirjanpidon. Sinun on annettava:

* debug-nimi, joka välitetään konstruktorille;
* tapahtuma, joka kutsuu `request()`-metodia;
* `finalize()`-siivous.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Säännöt

* Kutsu `request()`-metodia, kun tapahtuma ilmenee. Myöhemmät kutsut jätetään huomiotta.
* `requested`-signaali lähetetään kerran.
* `finalize()` kutsutaan täsmälleen kerran pyynnön jälkeen. Älä kutsu sitä itse.
* Irrota signaalit ja vapauta resurssit `finalize()`-metodissa.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Palauttaa, onko peruutusta pyydetty.

**Käyttötapaukset:** vältä uuden työn aloittamista peruutuksen jälkeen, varmista tila testiassertioilla, suojaa siivous.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Palauttaa nimen, joka välitettiin `super(name)`-kutsulle.

**Käyttötapaukset:** lokit, debuggerin tunnisteet, testiassertiot.

### CustomCancel.request

```gdscript
func request() -> void
```

Pyytää peruutusta, lähettää `requested`-signaalin ja kutsuu `finalize()`-metodia kerran.

**Käyttötapaukset**

* Painike tai syötetoiminto pyytää peruutusta.
* Elinkaariobjekti vapautetaan.
* Mukautettu protokolla vastaanottaa keskeytysviestin.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Siivouskoukku, joka kutsutaan täsmälleen kerran pyynnön jälkeen.

**Käyttötapaukset**

* Irrota lähdesignaali.
* Vapauta ajastin tai taustatyöntekijä.
* Tyhjennä viittaukset.

Älä kutsu sitä suoraan.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Täydellinen esimerkki: mukautettu peruutus metodista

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

`MonitoredCustomTask` on `CustomTask`, joka raportoi lukkiutumiset lisäosan monitorille. Käytä sitä, kun bugi voisi jättää tehtävän odottamaan ikuisesti.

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

Kutsutaan säännöllisesti, kun tehtävä on odottava. Palauta `true` vain, kun mikään tuleva tapahtuma ei voi ratkaista sitä. Monitori kutsuu `release_cancel()`-metodia, kun `is_indefinitely_pending()` on palauttanut `true`-arvon `godot_task/monitor/confirm_frames` peräkkäisessä tarkistuksessa (oletus `2`).

**Käyttötapaukset**

* Havaitse vapautettu signaalin omistaja.
* Havaitse kadonnut työntekijä/yhteys.
* Havaitse mahdoton tila tilakoneessa.

Älä käytä sitä tavallisena aikakatkaisulogiikkana; käytä siihen `Cancel.timeout`-ominaisuutta.

## MonitoredCustomCancel

`MonitoredCustomCancel` on `CustomCancel`, joka raportoi lukkiutumiset. Palauta `true` `is_indefinitely_pending()`-metodista, kun peruutuslähde ei voi enää laueta. Monitori kutsuu `request()`-metodia, kun määritetty määrä peräkkäisiä `true`-tuloksia on saatu (`godot_task/monitor/confirm_frames`, oletus `2`).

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

## Tarkistuslista mukautetuille toteutuksille

1. Kutsu `super(name)` `_init`-metodissa.
2. Valmistu tai peruuta täsmälleen kerran.
3. Toteuta `finalize()`.
4. Irrota signaalit, jotka yhdistit.
5. Käytä `get_cascade_cancel()`-metodia tavallisille `Task`-lapsitehtäville.
6. Käytä `temporary_wait`- / `temporary_release`-metodeja `CustomTask`-lapsitehtäville.
7. Periytä valvottu variantti, jos ikuinen odottaminen on mahdollista, ja pidä `is_indefinitely_pending()` arvossa true peräkkäisten tarkistusten ajan.
8. Lisää testit valmistumis-, peruutus- ja siivouspoluille.
