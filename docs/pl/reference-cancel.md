[Powrót do indeksu dokumentacji](index.md)

<a id="cancel-reference"></a>

# Dokumentacja Cancel

`Cancel` to jednokierunkowe żądanie anulowania. Rozpoczyna się w stanie oczekiwania, jednokrotnie przechodzi w stan żądania i nigdy nie wraca do stanu oczekiwania.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

Zobacz [Koncepcje](concepts.md#cancellation), aby poznać semantykę anulowania.

<a id="members"></a>

## Składowe

### Cancel.SKIP

Wartość wieloznaczna dla argumentów filtrowania sygnału.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Emitowany dokładnie raz, gdy zażądano anulowania. Preferuj `is_requested()`, gdy żądanie mogło już zostać zgłoszone.

**Przypadki użycia**

* Uruchom czyszczenie natychmiast, gdy źródło anulowania zadziała.
* Zaktualizuj interfejs użytkownika (włącz/wyłącz przycisk).
* Przekieruj `Cancel` do innego systemu.

<a id="method-index"></a>

## Indeks metod

| Metoda | Zwraca | Typowe zastosowanie |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Źródło, dla którego już zgłoszono żądanie. |
| [with_operators](#cancelwith_operators) | `Array` | Ręczne/zewnętrzne anulowanie. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Anulowanie po wyemitowaniu nazwanego sygnału. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Anulowanie po wyemitowaniu `Signal`. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Anulowanie przy pasującej emisji. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | To samo, z filtrem w tablicy. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Wariant z filtrowaniem dla `Signal`. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | To samo, z filtrem w tablicy. |
| [from](#cancelfrom) | `Cancel` | Normalizacja dynamicznej wartości INIT. |
| [from_v](#cancelfrom_v) | `Cancel` | To samo, z tablicą INIT. |
| [timeout](#canceltimeout) | `Cancel` | Termin ostateczny. |
| [deferred](#canceldeferred) | `Cancel` | Anulowanie na końcu bieżącej klatki. |
| [merged](#cancelmerged) | `Cancel` | Łączenie źródeł anulowania. |
| [merged_v](#cancelmerged_v) | `Cancel` | To samo, z tablicą. |
| [is_requested](#cancelis_requested) | `bool` | Odczyt stanu anulowania. |
| [get_name](#cancelget_name) | `StringName` | Nazwa diagnostyczna. |

<a id="creation"></a>

## Tworzenie

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Tworzy już zażądane anulowanie.

**Przypadki użycia**

* Reprezentuj natychmiastowe przerwanie.
* Przerwij wcześniej metodę zwracającą `Cancel`.
* Testuj ścieżki anulowania.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Zwraca `[cancel, request: Callable]`.

**Przypadki użycia**

* Przekieruj zdarzenie niezwiązane z sygnałem (wywołanie metody, akcję interfejsu użytkownika).
* Pozwól narzędziu edytora ręcznie zażądać anulowania.
* Zbuduj niestandardowe anulowanie bez klasy.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Wywołaj `request` raz. Późniejsze wywołania są ignorowane.

<a id="signal-sources"></a>

## Źródła sygnałów

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Żąda anulowania, gdy zostanie wyemitowany sygnał o podanej nazwie.

**Przypadki użycia**

* Anuluj zadanie, gdy węzeł opuszcza drzewo lub zamyka się okno dialogowe.
* Użyj istniejącego sygnału `completed` (domyślnej nazwy).
* Powiąż długotrwałe oczekiwanie z sygnałem cyklu życia.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Żąda anulowania, gdy `Signal` zostanie wyemitowany.

**Przypadki użycia**

* Obiekt wywołujący ma już obiekt sygnału.
* Przekaż sygnał przez ogólne API.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Żąda anulowania przy emisji sygnału pasującej do filtra.

**Przypadki użycia**

* Anuluj tylko wtedy, gdy usuwany jest określony element.
* Ignoruj niepowiązane zmiany stanu.
* Filtruj według identyfikatora, a dla pozostałych użyj `Cancel.SKIP`.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Wariant niebędący vararg dla tablicy filtrów.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Wariant z filtrowaniem, który przyjmuje wartość `Signal`.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Wariant niebędący vararg dla tablicy filtrów.

<a id="normalization"></a>

## Normalizacja

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Normalizuje dynamiczną wartość INIT do anulowania. Zobacz
[tabelę INIT dla Cancel](concepts.md#init-normalization).

**Przypadki użycia**

* Zbuduj ogólne API anulowania.
* Akceptuj sygnał, obiekt, anulowanie lub opis zadania.
* Obsługuj źródła anulowania dostarczane przez wtyczki.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Wariant niebędący vararg. Przekaż tablicę argumentów, którą otrzymałby `from`:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Czas i kompozycja

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Żąda anulowania po `timeout_` sekundach. Wartość `0` lub mniejsza powoduje natychmiastowe zgłoszenie żądania.

**Przypadki użycia**

* Ogranicz żądanie sieciowe lub długie oczekiwanie.
* Zaimplementuj termin ponownej próby.
* Zabezpiecz przed zablokowanym niestandardowym zadaniem.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Żąda anulowania na końcu bieżącej klatki.

**Przypadki użycia**

* Anuluj po zakończeniu bieżącego wywołania zwrotnego.
* Unikaj anulowania podczas modyfikowania kontenera.
* Testuj zachowanie „anuluj po jednej turze”.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Żąda anulowania, gdy dowolne wejście zgłosi żądanie. Puste `merged()` ma już zgłoszone żądanie.

**Przypadki użycia**

* Połącz limit czasu, przycisk anulowania interfejsu użytkownika i sygnał cyklu życia.
* Pozwól kilku systemom zatrzymać to samo zadanie.
* Scentralizuj źródła anulowania dla ekranu.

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

Wariant niebędący vararg dla tablicy wartości INIT.

<a id="inspection"></a>

## Inspekcja

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true` po zgłoszeniu żądania anulowania. Nigdy nie wraca do `false`.

**Przypadki użycia**

* Sprawdź, czy czyszczenie już się odbyło.
* Unikaj planowania dalszej pracy po anulowaniu.
* Weryfikuj stan w testach.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Zwraca nazwę diagnostyczną, taką jak `&"Cancel.timeout"`. Nazwa nie jest unikalna.

**Przypadki użycia**

* Rejestrowanie.
* Etykiety debuggera.
* Asercje testów.
