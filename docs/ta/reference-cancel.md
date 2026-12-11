[ஆவணக் குறியீட்டுக்குத் திரும்பு](index.md)

<a id="cancel-reference"></a>

# Cancel குறிப்பு

`Cancel` என்பது ஒருவழி ரத்துக் கோரிக்கை. இது நிலுவையில் தொடங்கி, ஒருமுறை கோரப்பட்டதாக மாறி, மீண்டும் நிலுவைக்குத் திரும்பாது.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

ரத்து நடத்தை பற்றி [கருத்துருக்கள்](concepts.md#cancellation) பார்க்கவும்.

<a id="members"></a>

## உறுப்புகள்

### Cancel.SKIP

வடிகட்டப்பட்ட சிக்னல் வாதங்களுக்கான வைல்ட்கார்டு மதிப்பு.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

ரத்து கோரப்பட்டபோது சரியாக ஒருமுறை வெளியிடப்படும். கோரிக்கை ஏற்கனவே நிகழ்ந்திருக்கக்கூடும் எனில் `is_requested()` க்கு முன்னுரிமை கொடுக்கவும்.

**பயன்பாட்டு நிலைகள்**

* ரத்து மூலம் தூண்டப்பட்டதும் உடனடியாக சுத்தப்படுத்துதலை இயக்கவும்.
* UI ஐப் புதுப்பிக்கவும் (ஒரு பொத்தானை இயக்கு/முடக்கு).
* ஒரு `Cancel` ஐ மற்றொரு அமைப்புக்கு இணைக்கவும்.

<a id="method-index"></a>

## முறை அட்டவணை

| முறை | திருப்பித் தருவது | வழக்கமான பயன்பாட்டு நிலை |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | ஏற்கனவே கோரப்பட்ட ஒரு மூலம். |
| [with_operators](#cancelwith_operators) | `Array` | கைமுறை/வெளிப்புற ரத்து. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | பெயரிடப்பட்ட சிக்னல் தூண்டப்படும்போது ரத்து செய். |
| [from_signal](#cancelfrom_signal) | `Cancel` | ஒரு `Signal` தூண்டப்படும்போது ரத்து செய். |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | பொருந்தும் வெளியீட்டில் ரத்து செய். |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | அதுவே, வடிகட்டி ஒரு வரிசையில். |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | `Signal` க்கான வடிகட்டப்பட்ட மாறுபாடு. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | அதுவே, வடிகட்டி ஒரு வரிசையில். |
| [from](#cancelfrom) | `Cancel` | மாறும் INIT மதிப்பை இயல்பாக்கு. |
| [from_v](#cancelfrom_v) | `Cancel` | அதுவே, INIT வரிசையுடன். |
| [timeout](#canceltimeout) | `Cancel` | காலக்கெடு. |
| [deferred](#canceldeferred) | `Cancel` | தற்போதைய பிரேமின் முடிவில் ரத்து செய். |
| [merged](#cancelmerged) | `Cancel` | ரத்து மூலங்களை இணை. |
| [merged_v](#cancelmerged_v) | `Cancel` | அதுவே, ஒரு வரிசையுடன். |
| [is_requested](#cancelis_requested) | `bool` | ரத்து நிலையைப் படி. |
| [get_name](#cancelget_name) | `StringName` | பிழைத்திருத்தப் பெயர். |

<a id="creation"></a>

## உருவாக்கம்

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

ஏற்கனவே கோரப்பட்ட ஒரு `Cancel` ஐ உருவாக்குகிறது.

**பயன்பாட்டு நிலைகள்**

* உடனடி நிறுத்தத்தைக் குறிக்கவும்.
* `Cancel` திருப்பித் தரும் ஒரு முறையை உடனடியாக முடிக்கவும்.
* ரத்து பாதைகளைச் சோதிக்கவும்.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

`[cancel, request: Callable]` ஐத் திருப்பித் தருகிறது.

**பயன்பாட்டு நிலைகள்**

* சிக்னல் அல்லாத நிகழ்வை இணைக்கவும் (ஒரு முறை அழைப்பு, ஒரு UI செயல்).
* ஒரு எடிட்டர் கருவி கைமுறையாக ரத்தைக் கோர அனுமதிக்கவும்.
* வகுப்பு இல்லாமல் தனிப்பயன் ரத்தை உருவாக்கவும்.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

`request` ஐ ஒருமுறை அழைக்கவும். பிறகு வரும் அழைப்புகள் புறக்கணிக்கப்படும்.

<a id="signal-sources"></a>

## சிக்னல் மூலங்கள்

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

பெயரிடப்பட்ட சிக்னல் தூண்டப்படும்போது ரத்தைக் கோருகிறது.

**பயன்பாட்டு நிலைகள்**

* ஒரு முனை மரத்திலிருந்து வெளியேறும்போது அல்லது ஒரு உரையாடல் மூடப்படும்போது பணியை ரத்து செய்யவும்.
* ஏற்கனவே உள்ள `completed` சிக்னலைப் பயன்படுத்தவும் (இயல்புநிலைப் பெயர்).
* நீண்ட நேரம் இயங்கும் காத்திருப்பை ஒரு வாழ்நாள் சிக்னலுடன் இணைக்கவும்.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

`Signal` தூண்டப்படும்போது ரத்தைக் கோருகிறது.

**பயன்பாட்டு நிலைகள்**

* அழைப்பவரிடம் ஏற்கனவே ஒரு சிக்னல் பொருள் உள்ளது.
* ஒரு பொதுவான API வழியாக சிக்னலை அனுப்பவும்.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

பொருந்தும் சிக்னல் வெளியீட்டில் ரத்தைக் கோருகிறது.

**பயன்பாட்டு நிலைகள்**

* ஒரு குறிப்பிட்ட உருப்படி அகற்றப்படும்போது மட்டும் ரத்து செய்யவும்.
* தொடர்பில்லாத நிலை மாற்றங்களைப் புறக்கணிக்கவும்.
* id மூலம் வடிகட்டி, மற்றவற்றுக்கு `Cancel.SKIP` ஐப் பயன்படுத்தவும்.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

வடிகட்டி வரிசைக்கான vararg அல்லாத மாறுபாடு.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

`Signal` மதிப்பை எடுக்கும் வடிகட்டப்பட்ட மாறுபாடு.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

வடிகட்டி வரிசைக்கான vararg அல்லாத மாறுபாடு.

<a id="normalization"></a>

## இயல்பாக்கம்

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

மாறும் INIT மதிப்பை ஒரு Cancel ஆக இயல்பாக்குகிறது. [Cancel INIT அட்டவணையை](concepts.md#init-normalization) பார்க்கவும்.

**பயன்பாட்டு நிலைகள்**

* பொதுவான ரத்து API ஐ உருவாக்கவும்.
* ஒரு சிக்னல், ஒரு பொருள், ஒரு Cancel அல்லது ஒரு பணி விவரத்தை ஏற்கவும்.
* செருகுநிரல் வழங்கும் ரத்து மூலங்களை ஆதரிக்கவும்.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

vararg அல்லாத மாறுபாடு. `from` பெற்றிருக்கும் வாத வரிசையை அனுப்பவும்:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## நேரம் மற்றும் கலவை

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

`timeout_` வினாடிகளுக்குப் பிறகு ரத்தைக் கோருகிறது. `0` அல்லது அதற்குக் குறைவான மதிப்பு உடனடியாகக் கோருகிறது.

**பயன்பாட்டு நிலைகள்**

* பிணையக் கோரிக்கை அல்லது நீண்ட காத்திருப்புக்கு எல்லை விதிக்கவும்.
* மீண்டும் முயற்சிக்கும் காலக்கெடுவைச் செயல்படுத்தவும்.
* சிக்கித் தங்கிய தனிப்பயன் பணியிலிருந்து பாதுகாக்கவும்.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

தற்போதைய பிரேமின் முடிவில் ரத்தைக் கோருகிறது.

**பயன்பாட்டு நிலைகள்**

* தற்போதைய கால்பேக் முடிந்த பிறகு ரத்து செய்யவும்.
* ஒரு கொள்கலம் மாற்றப்படும்போது ரத்து செய்வதைத் தவிர்க்கவும்.
* "ஒரு சுற்றுக்குப் பிறகு ரத்து" நடத்தையைச் சோதிக்கவும்.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

ஏதேனும் உள்ளீடு கோரும்போது கோருகிறது. காலியான `merged()` ஏற்கனவே கோரப்பட்டுள்ளது.

**பயன்பாட்டு நிலைகள்**

* ஒரு நேர வரம்பு, ஒரு UI ரத்து பொத்தான் மற்றும் ஒரு வாழ்நாள் சிக்னலை இணைக்கவும்.
* பல அமைப்புகள் ஒரே பணியை நிறுத்த அனுமதிக்கவும்.
* ஒரு திரைக்கான ரத்து மூலங்களை மையப்படுத்தவும்.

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

INIT மதிப்புகளின் வரிசைக்கான vararg அல்லாத மாறுபாடு.

<a id="inspection"></a>

## பரிசோதனை

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

ரத்து கோரப்பட்டவுடன் `true`. ஒருபோதும் `false` ஆகத் திரும்பாது.

**பயன்பாட்டு நிலைகள்**

* சுத்தப்படுத்துதல் ஏற்கனவே இயங்கியதா என்பதைச் சரிபார்க்கவும்.
* ரத்துக்குப் பிறகு கூடுதல் வேலையைத் திட்டமிடுவதைத் தவிர்க்கவும்.
* சோதனைகளில் நிலையை உறுதிப்படுத்தவும்.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

`&"Cancel.timeout"` போன்ற பிழைத்திருத்தப் பெயரைத் திருப்பித் தருகிறது. பெயர் தனித்துவமானது அல்ல.

**பயன்பாட்டு நிலைகள்**

* பதிவு செய்தல்.
* பிழைத்திருத்தி லேபிள்கள்.
* சோதனை உறுதிப்படுத்தல்கள்.
