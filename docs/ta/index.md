[README](../../README.ta.md) க்குத் திரும்பு

<a id="godot-task-documentation"></a>

# Godot Task ஆவணம்

Godot Task என்பது GDScript துணைக்கருவி; இது signals, coroutines, timers, resource loads மற்றும் HTTP requests ஆகியவற்றுக்கான ஒரே await செய்யக்கூடிய சுருக்கத்தை வழங்குகிறது. callbacks nested ஆக வேண்டியிருக்கும் pseudo-asynchronous code-க்கு இது வடிவமைக்கப்பட்டுள்ளது.

```gdscript
var result: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_signal_name(self, &"completed"),
	Task.any(
		Task.from_method_name(self, &"load_data"),
		Task.http_get("https://example.com/data.json")),
])
```

<a id="documentation-map"></a>

## ஆவண வரைபடம்

| ஆவணம் | இதை எப்போது படிக்க வேண்டும்... |
| --- | --- |
| [கருத்துருக்கள்](concepts.md) | நிலைகள், ரத்துச் செய்தல், INIT மதிப்புகள் மற்றும் கண்காணிப்பைப் புரிந்துகொள்ள |
| [Task குறிப்பு](reference-task.md) | `Task` method, அதன் முடிவு மற்றும் பயன்பாட்டு நிலைகளைத் தேட |
| [Cancel குறிப்பு](reference-cancel.md) | `Cancel` மூலம் அல்லது ரத்துச் செய்யும் முறையைத் தேட |
| [தனிப்பயன் Task-கள் மற்றும் Cancel-கள்](reference-custom.md) | உங்கள் சொந்த `Task` அல்லது `Cancel` ஐச் செயல்படுத்த |
| [செய்முறைகள்](recipes.md) | ஒரு குறிப்பிட்ட சூழலுக்கான pattern-ஐ நகலெடு |

<a id="requirements-and-installation"></a>

## தேவைகள் மற்றும் நிறுவல்

* Godot **4.8** அல்லது அதற்குப் பிறகு.
* `addons/godot-task` ஐ உங்கள் project-க்குள் நகலெடுக்கவும்.
* **Project > Project Settings > Plugins** இல் **Godot Task** ஐ இயக்கவும்.
* செருகுநிரல் `_TaskAutoload` singleton-ஐத் தானாகச் சேர்க்கிறது.

<a id="what-the-add-on-gives-you"></a>

## துணைக்கருவி உங்களுக்கு வழங்குவது

* `Task`: **pending**, **completed** மற்றும் **canceled** நிலைகளைக் கொண்ட எதிர்காலத்தில் தீர்மானிக்கப்படும் மதிப்பு.
* `Cancel`: ஒருவழி ரத்துச் செய்யும் கோரிக்கை; இதை இணைக்கலாம், நேரமிடலாம் மற்றும் signal arguments மூலம் வடிகட்டலாம்.
* `CustomTask` / `CustomCancel`: வெளிப்புற நிகழ்வுகளுக்கான நீட்டிப்புப் புள்ளிகள்.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: deadlock-ஐ அறிவிக்கும் தனிப்பயன் செயலாக்கங்களுக்கான task மற்றும் cancel அடிப்படை வகுப்புகள்.
* இணைப்பிகள்: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* நிலையான மூலங்கள்: methods, bound methods, signals, filtered signals, delays, frame எல்லைகள், resource loads மற்றும் HTTP requests.

<a id="five-minute-tour"></a>

## ஐந்து நிமிடச் சுற்றுப்பயணம்

<a id="await-a-value"></a>

### மதிப்பை await செய்

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### signal ஒன்றை await செய்

முடிவு signal arguments-ஐக் கொண்ட `Array` ஆகும்.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### method அல்லது coroutine-ஐ await செய்

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### காத்திருப்பை ரத்துச் செய்

`Cancel` ஒன்றை அளிப்பது காத்திருப்பையும் **மற்றும்** task-ஐயும் ரத்துச் செய்கிறது.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Task-களை இணை

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Project அமைப்புகள்

செருகுநிரல் இந்த அமைப்புகளை **Project > Project Settings** இல் வரையறுக்கிறது:

| அமைப்பு | இயல்புநிலை | நோக்கம் |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Deadlock கண்காணிப்பை இயக்கு. |
| `godot_task/monitor/max_recursion` | `3` | Deadlock கண்டறியப்பட்ட பிறகு அதிகபட்சத் தொடர் கண்காணிப்புச் சுற்றுகள். `0` follow-ups-ஐ முடக்கும். |
| `godot_task/monitor/confirm_frames` | `2` | ஒரு task/cancel தீர்க்கப்படுவதற்கு முன் தேவையான தொடர்ச்சியான `true` முடிவுகள். |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | வெளியேறும்போது மீதமுள்ள கண்காணிக்கப்படும் பொருட்களை ரத்துச் செய். |
| `godot_task/debug/suppress_error_message` | `false` | துணைக்கருவியின் பிழைச் செய்திகளை மறை. |
| `godot_task/debug/enable_strict_method_validation` | `false` | task உருவாக்கப்படும்போது method signatures-ஐச் சரிபார். |
| `godot_task/debug/enable_strict_signal_validation` | `false` | cancel/task உருவாக்கப்படும்போது signal filters-ஐச் சரிபார். |

<a id="license"></a>

## உரிமம்

MIT. [LICENSE](../../LICENSE) பார்க்கவும்.
