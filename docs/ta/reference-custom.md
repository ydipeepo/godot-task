[ஆவணக் குறியீட்டுக்குத் திரும்பு](index.md)

<a id="custom-tasks-and-cancels"></a>

# தனிப்பயன் பணிகள் மற்றும் ரத்துகள்

உள்ளமைந்த தொழிற்சாலைகள் பெரும்பாலான நிகழ்வுகளை உள்ளடக்குகின்றன. ஒரு வெளிப்புற நிகழ்வு அல்லது வளத்திற்கு அதன் சொந்த வகை தேவைப்படும்போது, இந்த வகுப்புகளிலிருந்து வழிபெறுங்கள்.

| அடிப்படை | எப்போது பயன்படுத்த வேண்டும் |
| --- | --- |
| `CustomTask` | உங்களுக்கு தனிப்பயன் `Task` செயலாக்கம் தேவைப்படும்போது. |
| `CustomCancel` | உங்களுக்கு தனிப்பயன் ரத்து மூலம் தேவைப்படும்போது. |
| `MonitoredCustomTask` | ஒரு தனிப்பயன் பணி முடக்கநிலைக்கு செல்லக்கூடும் மற்றும் கண்டறியப்பட வேண்டும். |
| `MonitoredCustomCancel` | ஒரு தனிப்பயன் ரத்து சிக்கிக்கொள்ளக்கூடும் மற்றும் கண்டறியப்பட வேண்டும். |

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

`CustomTask` ஆனது `Task` பதிவேட்டைச் செயல்படுத்துகிறது. நீங்கள் வழங்க வேண்டியவை:

* கட்டுப்படுத்திக்கு அனுப்பப்படும் பிழைத்திருத்தப் பெயர்;
* `release_complete(result)` அல்லது `release_cancel()` ஐ அழைக்கும் நிகழ்வு;
* `finalize()` சுத்தம் செய்தல்.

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

### விதிகள்

* `release_complete` அல்லது `release_cancel` ஐ **சரியாக ஒருமுறை** அழைக்கவும்.
* பணி முடிவடைந்த பிறகு `finalize()` சரியாக ஒருமுறை அழைக்கப்படும். அதை நீங்களே அழைக்க வேண்டாம்.
* `finalize()` இல் சமிக்ஞைகளைத் துண்டிக்கவும் மற்றும் வளங்களை விடுவிக்கவும்.
* ஒரு `CustomTask` நிலுவையில் தொடங்குகிறது. நீங்கள் அதை விடுவிக்கும் வரை அது முடிவடையாது.
* நீங்கள் மற்றொரு `CustomTask` ஐ await செய்தால், `temporary_wait` / `temporary_release` ஐப் பயன்படுத்தவும்.
* நீங்கள் ஒரு எளிய `Task` ஐ await செய்தால், ரத்தாக `get_cascade_cancel()` ஐ அனுப்பவும்.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

`super(name)` க்கு அனுப்பப்பட்ட பெயரை வழங்குகிறது. `Task.get_name` ஐச் செயல்படுத்துகிறது.

**பயன்பாட்டு நிகழ்வுகள்:** பதிவுகள், பிழைத்திருத்தி லேபிள்கள், சோதனை உறுதிமொழிகள்.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

`CustomTask` ஆல் பராமரிக்கப்படும் நிலையை வழங்குகிறது.

**பயன்பாட்டு நிகழ்வுகள்:** சரியான நிலை தேவைப்படும் கண்டறிதல் மற்றும் பதிவு.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

இந்தப் பணி நிறைவு அல்லது ரத்து மூலம் தீரும்போது கோரப்படும் பகிரப்பட்ட ரத்தை வழங்குகிறது.
பணி ஏற்கனவே முடிவடைந்திருந்தால், திருப்பித் தரப்படும் cancel ஏற்கனவே கோரப்பட்டுள்ளது.

**பயன்பாட்டு நிகழ்வுகள்**

* மூலப் பணி தீரும்போது குழந்தை நிற்கும் வகையில் இதை குழந்தை `Task.wait(cancel)` க்கு அனுப்பவும்.
* இணைப்பிகள் மற்றும் தனிப்பயன் பணிகளில் அனாதை காத்திருப்புகளைத் தடுக்கவும்.
* மூல முடிவு மட்டுமே இன்னும் தேவைப்படும்போது பின்னணி வேலையை நிறுத்தவும்.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

திரும்பிய ரத்தை கைமுறையாகக் கோர வேண்டாம்.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

`release_complete` அல்லது `release_cancel` அழைக்கப்படும் வரை காத்திருக்கிறது. ஒரு ரத்து கோரிக்கை `release_cancel` மூலம் இந்தப் பணியை ரத்து செய்கிறது.

**பயன்பாட்டு நிகழ்வுகள்:** அழைப்பாளர்கள் உள்ளமைந்த பணியைப் போலவே தனிப்பயன் பணிக்காகக் காத்திருக்கிறார்கள்.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

முடிவைச் சேமித்து, நிறைவு நிலைக்கு மாறி, காத்திருப்பவர்களை எழுப்புகிறது.

**பயன்பாட்டு நிகழ்வுகள்**

* வெளிப்புற செயல்பாடு வெற்றிபெறும்போது நிறைவு செய்யவும்.
* கைமுறை பைப்லைனின் இறுதி மதிப்பை வெளியிடவும்.
* தனிப்பயன் நிகழ்வுப் பாலத்திலிருந்து ஒரு மதிப்பைத் திருப்பித் தரவும்.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

ரத்து நிலைக்கு மாறி காத்திருப்பவர்களை எழுப்புகிறது. `wait()` ஆனது `null` ஐத் திருப்பித் தருகிறது.

**பயன்பாட்டு நிகழ்வுகள்**

* வெளிப்புற செயல்பாட்டைத் தோல்வியடையச் செய்யவும்.
* தேவையான பொருள் மறைந்துவிட்டால் கைவிடவும்.
* தனிப்பயன் நேரம் முடிதல் அல்லது சரிபார்ப்புத் தோல்வியைச் செயல்படுத்தவும்.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

அழைப்பாளரின் ரத்தை அதில் பதிவு செய்யாமல் மற்றொரு `CustomTask` க்காகக் காத்திருக்கிறது. `object` ஆக `self` ஐ அனுப்பவும்.

**பயன்பாட்டு நிகழ்வுகள்**

* உள்ளமைப் பணியின் காத்திருப்பவர்களை இடையூறு செய்யாமல் தனிப்பயன் பணிகளை இணைக்கவும்.
* பல தனிப்பயன் பணிகளிலிருந்து பகிரப்பட்ட பணிக்காகக் காத்திருக்கவும்.
* `temporary_release` மூலம் குறிப்பிட்ட காத்திருப்பவரை விடுவிக்கவும்.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

ஒவ்வொரு அழைப்பும் `temporary_release` உடன் இணைக்கப்பட வேண்டும், பொதுவாக `finalize()` இல்.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

`temporary_wait(object)` ஆல் உருவாக்கப்பட்ட காத்திருப்பை விடுவிக்கிறது. `temporary_wait` க்கு முன் நிகழும் விடுவிப்பு நினைவில் வைக்கப்படும், எனவே காத்திருப்பு உடனடியாகத் திரும்பும்.

**பயன்பாட்டு நிகழ்வுகள்**

* உள்ளமைப் பணியை ரத்து செய்யாமல் ஒரு சார்பை ரத்து செய்யவும்.
* `finalize()` இல் சுத்தம் செய்யவும்.
* அதன் சார்புகள் நிராகரிக்கப்படும்போது ஒரு பணி தீர அனுமதிக்கவும்.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

பணி தீரும்போது சரியாக ஒருமுறை அழைக்கப்படும் சுத்தம் செய்யும் கொக்கி.

**பயன்பாட்டு நிகழ்வுகள்**

* சமிக்ஞைகளைத் துண்டிக்கவும்.
* வேலையாளர் முனைகள்/டைமர்களை விடுவிக்கவும்.
* `temporary_wait` குறிப்புகளை விடுவிக்கவும்.

அதை நேரடியாக அழைக்க வேண்டாம்.

<a id="complete-example-signal-backed-custom-task"></a>

### முழுமையான எடுத்துக்காட்டு: சமிக்ஞை ஆதரவு தனிப்பயன் பணி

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

### முழுமையான எடுத்துக்காட்டு: தனிப்பயன் பணிகளை இணைத்தல்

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

`CustomCancel` ஆனது `Cancel` பதிவேட்டைச் செயல்படுத்துகிறது. நீங்கள் வழங்க வேண்டியவை:

* கட்டுப்படுத்திக்கு அனுப்பப்படும் பிழைத்திருத்தப் பெயர்;
* `request()` ஐ அழைக்கும் நிகழ்வு;
* `finalize()` சுத்தம் செய்தல்.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### விதிகள்

* நிகழ்வு நிகழும்போது `request()` ஐ அழைக்கவும். பிந்தைய அழைப்புகள் புறக்கணிக்கப்படும்.
* `requested` ஒருமுறை வெளியிடப்படும்.
* கோரிக்கைக்குப் பிறகு `finalize()` சரியாக ஒருமுறை அழைக்கப்படும். அதை நீங்களே அழைக்க வேண்டாம்.
* `finalize()` இல் சமிக்ஞைகளைத் துண்டிக்கவும் மற்றும் வளங்களை விடுவிக்கவும்.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

ரத்து கோரப்பட்டுள்ளதா என்பதை வழங்குகிறது.

**பயன்பாட்டு நிகழ்வுகள்:** ரத்துக்குப் பிறகு புதிய வேலையைத் தொடங்குவதைத் தவிர்க்கவும், சோதனைகளில் நிலையை உறுதிப்படுத்தவும், சுத்தம் செய்வதைப் பாதுகாக்கவும்.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

`super(name)` க்கு அனுப்பப்பட்ட பெயரை வழங்குகிறது.

**பயன்பாட்டு நிகழ்வுகள்:** பதிவுகள், பிழைத்திருத்தி லேபிள்கள், சோதனை உறுதிமொழிகள்.

### CustomCancel.request

```gdscript
func request() -> void
```

ரத்தைக் கோருகிறது, `requested` ஐ வெளியிடுகிறது, மற்றும் `finalize()` ஐ ஒருமுறை அழைக்கிறது.

**பயன்பாட்டு நிகழ்வுகள்**

* ஒரு பொத்தான் அல்லது உள்ளீட்டுச் செயல் ரத்தைக் கோருகிறது.
* ஒரு வாழ்நாள் பொருள் விடுவிக்கப்படுகிறது.
* ஒரு தனிப்பயன் நெறிமுறை கைவிடல் செய்தியைப் பெறுகிறது.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

கோரிக்கைக்குப் பிறகு சரியாக ஒருமுறை அழைக்கப்படும் சுத்தம் செய்யும் கொக்கி.

**பயன்பாட்டு நிகழ்வுகள்**

* மூல சமிக்ஞையைத் துண்டிக்கவும்.
* ஒரு டைமர் அல்லது வேலையாளரை விடுவிக்கவும்.
* குறிப்புகளை அழிக்கவும்.

அதை நேரடியாக அழைக்க வேண்டாம்.

<a id="complete-example-custom-cancel-from-a-method"></a>

### முழுமையான எடுத்துக்காட்டு: ஒரு முறையிலிருந்து தனிப்பயன் ரத்து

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

`MonitoredCustomTask` என்பது `CustomTask` ஆகும், இது துணைக்கூறு கண்காணிப்பானுக்கு முடக்கநிலைகளைப் புகாரளிக்கிறது. ஒரு பிழை பணியை எப்போதும் நிலுவையில் விட்டுச் செல்லக்கூடும் எனில் இதைப் பயன்படுத்தவும்.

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

பணி நிலுவையில் இருக்கும்போது காலமுறைப்படி அழைக்கப்படுகிறது. எந்த எதிர்கால நிகழ்வும் அதைத் தீர்க்க முடியாத போது மட்டும் `true` ஐத் திருப்பித் தரவும். `godot_task/monitor/confirm_frames` தொடர்ச்சியான சரிபார்ப்புகளில் (இயல்புநிலை `2`) `is_indefinitely_pending()` `true` ஐத் திருப்பித் தந்த பிறகு கண்காணிப்பான் `release_cancel()` ஐ அழைக்கிறது.

**பயன்பாட்டு நிகழ்வுகள்**

* விடுவிக்கப்பட்ட சமிக்ஞை உரிமையாளரைக் கண்டறியவும்.
* இழந்த வேலையாளர்/இணைப்பைக் கண்டறியவும்.
* நிலை இயந்திரத்தில் சாத்தியமற்ற நிலையைக் கண்டறியவும்.

இதை சாதாரண நேரம் முடிதல் தர்க்கமாகப் பயன்படுத்த வேண்டாம்; அதற்கு `Cancel.timeout` ஐப் பயன்படுத்தவும்.

## MonitoredCustomCancel

`MonitoredCustomCancel` என்பது `CustomCancel` ஆகும், இது முடக்கநிலைகளைப் புகாரளிக்கிறது. ரத்து மூலம் இனி செயல்பட முடியாதபோது `is_indefinitely_pending()` இல் `true` ஐத் திருப்பித் தரவும். உள்ளமைக்கப்பட்ட தொடர்ச்சியான `true` முடிவுகளுக்குப் பிறகு (`godot_task/monitor/confirm_frames`, இயல்புநிலை `2`) கண்காணிப்பான் `request()` ஐ அழைக்கிறது.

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

## தனிப்பயன் செயலாக்கங்களுக்கான சரிபார்ப்புப் பட்டியல்

1. `_init` இல் `super(name)` ஐ அழைக்கவும்.
2. சரியாக ஒருமுறை நிறைவு செய்யவும் அல்லது ரத்து செய்யவும்.
3. `finalize()` ஐச் செயல்படுத்தவும்.
4. நீங்கள் இணைத்த சமிக்ஞைகளைத் துண்டிக்கவும்.
5. எளிய `Task` குழந்தைகளுக்கு `get_cascade_cancel()` ஐப் பயன்படுத்தவும்.
6. `CustomTask` குழந்தைகளுக்கு `temporary_wait` / `temporary_release` ஐப் பயன்படுத்தவும்.
7. எப்போதும் காத்திருப்பது சாத்தியமானால் கண்காணிக்கப்படும் மாறுபாட்டிலிருந்து வழிபெறுங்கள், மேலும் தொடர்ச்சியான சரிபார்ப்புகளுக்கு `is_indefinitely_pending()` ஐ true ஆக வைத்திருங்கள்.
8. நிறைவு, ரத்து மற்றும் சுத்தம் செய்தல் பாதைகளுக்கான சோதனைகளைச் சேர்க்கவும்.
