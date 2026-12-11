[ஆவணக் குறியீட்டுக்குத் திரும்பு](index.md)

<a id="task-reference"></a>

# Task குறிப்பு

`Task` என்பது எதிர்காலத்தில் தீர்மானிக்கப்படும் மதிப்பையும், ஒத்துழைப்பு ரத்துசெய்தல் மூலத்தையும் குறிக்கும் `Awaitable` ஆகும். நிலை மாதிரிக்கு [கருத்துகள்](concepts.md) பார்க்கவும்.

```gdscript
var result: Variant = await task.wait(cancel)
```

`wait()` திரும்பிய பிறகு, task எப்போதும் முடிக்கப்பட்டதாகவோ ரத்துசெய்யப்பட்டதாகவோ இருக்கும். முடிக்கப்பட்ட task அதன் முடிவைத் திருப்பித் தரும்; ரத்துசெய்யப்பட்ட task `null` தரும்.

<a id="constants"></a>

## மாறிலிகள்

| மாறிலி | நோக்கம் |
| --- | --- |
| `Task.STATE_PENDING` | நிலுவையில், காத்திருப்பவர்கள் இல்லை. |
| `Task.STATE_PENDING_WITH_WAITERS` | நிலுவையில், குறைந்தது ஒரு காத்திருப்பவர். |
| `Task.STATE_COMPLETED` | முடிக்கப்பட்டது; முடிவு கிடைக்கிறது. |
| `Task.STATE_CANCELED` | ரத்துசெய்யப்பட்டது; முடிவு இல்லை. |
| `Task.SKIP` | வடிகட்டப்பட்ட signal arguments-க்கான wildcard. |

<a id="method-index"></a>

## முறைகள் அட்டவணை

| முறை | திருப்பித் தருவது | வழக்கமான பயன்பாடு |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | அறியப்பட்ட மதிப்பை மடக்கு. |
| [canceled](#taskcanceled) | `Task` | தோல்வியையோ உடனடி ரத்துசெய்தலையோ குறிக்கவும். |
| [never](#tasknever) | `Task` | ரத்துசெய்தல் வரும் வரை ஒரு கிளையை நிலுவையில் வைத்திருக்கவும். |
| [with_operators](#taskwith_operators) | `Array` | callback/கைமுறை நிறைவை இணைக்கவும். |
| [from_method_name](#taskfrom_method_name) | `Task` | பெயரால் ஒரு முறை அல்லது coroutine-ஐ await செய்யவும். |
| [from_method](#taskfrom_method) | `Task` | `Callable` அல்லது lambda-ஐ await செய்யவும். |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | நிலையான arguments உடன் பெயரிடப்பட்ட முறையை await செய்யவும். |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | அதே, arguments ஒரு array-ல். |
| [from_bound_method](#taskfrom_bound_method) | `Task` | நிலையான arguments உடன் callable-ஐ await செய்யவும். |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | அதே, arguments ஒரு array-ல். |
| [from_signal_name](#taskfrom_signal_name) | `Task` | பெயரிடப்பட்ட signal-ஐ await செய்யவும். |
| [from_signal](#taskfrom_signal) | `Task` | `Signal` மதிப்பை await செய்யவும். |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | பொருந்தும் signal வெளியீட்டை await செய்யவும். |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | அதே, filter ஒரு array-ல். |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | பொருந்தும் `Signal`-ஐ await செய்யவும். |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | அதே, filter ஒரு array-ல். |
| [from](#taskfrom) | `Task` | dynamic INIT மதிப்பை இயல்பாக்கு. |
| [from_v](#taskfrom_v) | `Task` | அதே, INIT ஒரு array-ல். |
| [then_method_name](#taskthen_method_name) | `Task` | பெயரிடப்பட்ட முறையுடன் தொடரவும். |
| [then_method](#taskthen_method) | `Task` | callable உடன் தொடரவும். |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | bound செய்யப்பட்ட பெயரிடப்பட்ட முறையுடன் தொடரவும். |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | அதே, arguments ஒரு array-ல். |
| [then_bound_method](#taskthen_bound_method) | `Task` | bound செய்யப்பட்ட callable உடன் தொடரவும். |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | அதே, arguments ஒரு array-ல். |
| [then](#taskthen) | `Task` | dynamic continuation-ஐ இயல்பாக்கு. |
| [then_v](#taskthen_v) | `Task` | அதே, continuation ஒரு array-ல். |
| [all](#taskall) | `Task` | எல்லா முடிவுகளுக்கும் காத்திரு. |
| [all_v](#taskall_v) | `Task` | அதே, ஒரு array உடன். |
| [all_settled](#taskall_settled) | `Task` | எல்லா விளைவுகளுக்கும் காத்திரு. |
| [all_settled_v](#taskall_settled_v) | `Task` | அதே, ஒரு array உடன். |
| [any](#taskany) | `Task` | முதல் முடிக்கப்பட்ட முடிவுக்காகக் காத்திரு. |
| [any_v](#taskany_v) | `Task` | அதே, ஒரு array உடன். |
| [race](#taskrace) | `Task` | முதல் settled task-க்காகக் காத்திரு. |
| [race_v](#taskrace_v) | `Task` | அதே, ஒரு array உடன். |
| [count](#taskcount) | `Task` | முடிக்கப்பட்ட inputs-ஐ எண்ணு. |
| [count_v](#taskcount_v) | `Task` | அதே, ஒரு array உடன். |
| [index](#taskindex) | `Task` | முதல் முடிக்கப்பட்ட input-இன் index. |
| [index_v](#taskindex_v) | `Task` | அதே, ஒரு array உடன். |
| [delay](#taskdelay) | `Task` | சில வினாடிகள் தூங்கு. |
| [defer](#taskdefer) | `Task` | deferred queue-இன் முடிவில் தொடரவும். |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | அடுத்த idle frame-இன் தொடக்கத்தில் தொடரவும். |
| [defer_idle](#taskdefer_idle) | `Task` | அடுத்த idle frame-இன் முடிவில் தொடரவும். |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | அடுத்த physics frame-இன் தொடக்கத்தில் தொடரவும். |
| [defer_physics](#taskdefer_physics) | `Task` | அடுத்த physics frame-இன் முடிவில் தொடரவும். |
| [unwrap](#taskunwrap) | `Task` | nested awaitable முடிவுகளைத் தட்டையாக்கு. |
| [load](#taskload) | `Task` | worker thread-இல் resource-ஐ load செய். |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | ஒரே அழைப்பில் `all_v`-ஐ await செய். |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | ஒரே அழைப்பில் `all_settled_v`-ஐ await செய். |
| [wait_any_v](#taskwait_any_v) | `Variant` | ஒரே அழைப்பில் `any_v`-ஐ await செய். |
| [wait_race_v](#taskwait_race_v) | `Variant` | ஒரே அழைப்பில் `race_v`-ஐ await செய். |
| [wait_count_v](#taskwait_count_v) | `Variant` | ஒரே அழைப்பில் `count_v`-ஐ await செய். |
| [wait_index_v](#taskwait_index_v) | `Variant` | ஒரே அழைப்பில் `index_v`-ஐ await செய். |
| [wait_delay](#taskwait_delay) | `Variant` | ஒரே அழைப்பில் `delay`-ஐ await செய். |
| [wait_defer](#taskwait_defer) | `Variant` | ஒரே அழைப்பில் `defer`-ஐ await செய். |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | ஒரே அழைப்பில் `defer_idle_frame`-ஐ await செய். |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | ஒரே அழைப்பில் `defer_idle`-ஐ await செய். |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | ஒரே அழைப்பில் `defer_physics_frame`-ஐ await செய். |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | ஒரே அழைப்பில் `defer_physics`-ஐ await செய். |
| [wait](#taskwait) | `Variant` | இந்த task-ஐ await செய். |
| [is_pending](#taskis_pending) | `bool` | pending நிலையைச் சோதி. |
| [is_completed](#taskis_completed) | `bool` | completed நிலையைச் சோதி. |
| [is_canceled](#taskis_canceled) | `bool` | canceled நிலையைச் சோதி. |
| [get_state](#taskget_state) | `int` | சரியான state constant-ஐப் படி. |
| [get_name](#taskget_name) | `StringName` | debug name-ஐப் படி. |

<a id="creation"></a>

## உருவாக்கம்

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

ஏற்கனவே முடிக்கப்பட்ட task-ஐ உருவாக்குகிறது.

**பயன்பாட்டு நிலைகள்**

* மற்றபடி `Task` திருப்பித் தரும் ஒரு function-இலிருந்து synchronous மதிப்பைத் திருப்பித் தரவும்.
* `then` chain-ஐத் தொடங்கவும்.
* இயல்புநிலை அல்லது fallback மதிப்பை வழங்கவும்.
* காத்திருக்கத் தேவையில்லாத tests எழுதவும்.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

ஏற்கனவே ரத்துசெய்யப்பட்ட task-ஐ உருவாக்குகிறது. `wait()` `null` தரும்.

**பயன்பாட்டு நிலைகள்**

* தோல்வியடைந்த validation அல்லது கிடைக்காத operation-ஐக் குறிக்கவும்.
* chain-ஐ short-circuit செய்யவும்.
* ரத்துசெய்தல் பாதைகளைச் சோதிக்கவும்.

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

தானாகவே ஒருபோதும் முடிவடையாத task-ஐ உருவாக்குகிறது.

**பயன்பாட்டு நிலைகள்**

* வேறு மூலம் அதை ரத்துசெய்யும் வரை ஒரு கிளையை நிலுவையில் வைத்திருக்கவும்.
* timeout மற்றும் ரத்துசெய்தல் நடத்தையைச் சோதிக்கவும்.
* ஒரு composition-இல் placeholder slot-ஐ வைத்திருக்கவும்.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

`[task, complete: Callable, cancel: Callable]` திருப்பித் தருகிறது.

**பயன்பாட்டு நிலைகள்**

* completion-ஐ callback மூலம் தெரிவிக்கும் API-ஐ மடக்கவும்.
* editor tool ஒரு task-ஐ கைமுறையாக முடிக்க அனுமதிக்கவும்.
* class இல்லாமல் custom event bridge உருவாக்கவும்.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

`complete` / `cancel`-இல் சரியாக ஒன்றை ஒருமுறை மட்டும் அழைக்கவும்.

<a id="methods-and-callables"></a>

## முறைகள் மற்றும் callables

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

பெயரிடப்பட்ட முறையை அழைத்து, அதன் return மதிப்பை முடிவாகப் பயன்படுத்துகிறது. ஒரு கூடுதல் `Callable` argument உள்ள முறை task-இன் cancellation callable-ஐப் பெறும்.

**பயன்பாட்டு நிலைகள்**

* `load_level()` போன்ற ஏற்கனவே உள்ள coroutine-ஐ மடக்கவும்.
* `wait()` முறையின் பொதுவான convention-ஐப் பின்பற்றவும் (இயல்புநிலைப் பெயர்).
* நீண்ட நேரம் இயங்கும் முறையை composable மதிப்பாக மாற்றவும்.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

`Callable`-ஐ நேரடியாக அழைக்கிறது.

**பயன்பாட்டு நிலைகள்**

* inline lambda-ஐப் பயன்படுத்தவும்.
* variable-இல் சேமிக்கப்பட்ட callable-ஐ மடக்கவும்.
* callable ஏற்கனவே ஒரு object reference-ஐக் கொண்டிருந்தால், அதைத் தனியாக வைத்திருக்க வேண்டாம்.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

முன்னால் சேர்க்கப்பட்ட arguments உடன் பெயரிடப்பட்ட முறையை அழைக்கிறது.

**பயன்பாட்டு நிலைகள்**

* parameterized முறையை மீண்டும் பயன்படுத்தவும்.
* partial application (`load("a")`, `load("b")`).
* composition-இல் call site-ஐச் சுருக்கமாக வைத்திருக்கவும்.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

argument array-க்கான non-vararg variant. Arguments dynamically உருவாக்கப்படும்போது இதைப் பயன்படுத்தவும்.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

முன்னால் சேர்க்கப்பட்ட arguments உடன் callable-ஐ அழைக்கிறது.

**பயன்பாட்டு நிலைகள்**

* receiver மற்றும் arguments-ஐ lambda-வுடன் bind செய்யவும்.
* பொதுவான callable-ஐ argument இல்லாத operation ஆக மாற்றவும்.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

argument array-க்கான non-vararg variant.

<a id="signals"></a>

## Signalகள்

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

பெயரிடப்பட்ட signal-இன் அடுத்த வெளியீட்டுக்காகக் காத்திருக்கிறது. முடிவு signal arguments-இன் `Array` ஆகும்.

**பயன்பாட்டு நிலைகள்**

* one-shot notification-ஐ await செய்யவும்.
* UI/animation/audio completion signal-ஐ await செய்யவும்.
* `completed` signal convention-ஐப் பின்பற்றவும் (இயல்புநிலைப் பெயர்).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

`Signal` மதிப்புக்காகக் காத்திருக்கிறது.

**பயன்பாட்டு நிலைகள்**

* அழைப்பவரிடம் ஏற்கனவே ஒரு signal object உள்ளது.
* பொதுவான API வழியாக signal-ஐ அனுப்பவும்.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

arguments filter-உடன் பொருந்தும் signal வெளியீட்டுக்காகக் காத்திருக்கிறது.

**பயன்பாட்டு நிலைகள்**

* குறிப்பிட்ட entity id-க்காகக் காத்திருக்கவும்.
* குறிப்பிட்ட state transition-க்காகக் காத்திருக்கவும்.
* தொடர்பில்லாத வெளியீடுகளைப் புறக்கணிக்கவும்.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

filter array-க்கான non-vararg variant.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

`Signal` மதிப்பை எடுக்கும் filtered variant.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

filter array-க்கான non-vararg variant.

<a id="normalization"></a>

## இயல்பாக்கம்

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

dynamic INIT மதிப்பை task ஆக இயல்பாக்குகிறது. [INIT அட்டவணை](concepts.md#init-normalization) பார்க்கவும்.

**பயன்பாட்டு நிலைகள்**

* மதிப்பு, callable, signal அல்லது task ஆகியவற்றை ஏற்கும் பொதுவான API உருவாக்கவும்.
* configuration-ஐ task source ஆக deserialize செய்யவும்.
* plugin வழங்கும் task descriptions-ஐ ஆதரிக்கவும்.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

`from`-இன் non-vararg variant.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## தொடர்ச்சிகள்

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

இந்த task முடிந்த பிறகு பெயரிடப்பட்ட முறையை இயக்குகிறது.

**பயன்பாட்டு நிலைகள்**

* தொடர் pipeline: load → parse → apply.
* awaits-ஐ nest செய்யாமல் ஒரு முடிவை post-process செய்யவும்.
* ஒவ்வொரு படியையும் பெயரிடப்பட்ட முறையாக வைத்திருக்கவும்.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

இந்த task ரத்துசெய்யப்பட்டால், continuation அழைக்கப்படாது; திருப்பித் தரப்படும் task ரத்துசெய்யப்பட்டதாக இருக்கும்.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

இந்த task முடிந்த பிறகு callable-ஐ இயக்குகிறது.

**பயன்பாட்டு நிலைகள்**

* inline மாற்றம்.
* முடிவை மற்றொரு வடிவமாக மாற்றவும்.
* முந்தைய முடிவு தேவைப்படும் coroutine-ஐத் தொடங்கவும்.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

முடிந்த பிறகு முன்னால் சேர்க்கப்பட்ட arguments உடன் பெயரிடப்பட்ட முறையை இயக்குகிறது.

**பயன்பாட்டு நிலைகள்**

* parameterized post-processing முறையை மீண்டும் பயன்படுத்தவும்.
* அடுத்த படிக்கு configuration அனுப்பவும்.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

argument array-க்கான non-vararg variant.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

முடிந்த பிறகு முன்னால் சேர்க்கப்பட்ட arguments உடன் callable-ஐ இயக்குகிறது.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

argument array-க்கான non-vararg variant.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

dynamic continuation-ஐ இயல்பாக்குகிறது. இது மதிப்பு, task, `wait()` முறை உள்ள object, callable அல்லது composite description ஆகியவற்றை ஏற்கிறது.

**பயன்பாட்டு நிலைகள்**

* தரவிலிருந்து pipelines உருவாக்கவும்.
* வேலை தேவையில்லாதபோது சாதாரண மதிப்புடன் தொடரவும்.
* பொருத்தமான `then_*` variant-க்கு dispatch செய்யவும்.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

`then`-இன் non-vararg variant.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## இணைப்பிகள்

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

எல்லா inputs-ம் முடிவடையக் காத்திருக்கிறது. முடிவு: input வரிசையில் முடிவுகளின் `Array`. ஏதேனும் input ரத்துசெய்யப்பட்டால் ரத்துசெய்கிறது. காலி input `[]` உடன் முடிகிறது.

**பயன்பாட்டு நிலைகள்**

* சுயாதீன வேலைகளை parallel-ஆக இயக்கவும்.
* scene-க்குள் நுழைவதற்கு முன் பல resources-ஐ load செய்யவும்.
* பல services-இலிருந்து முடிவுகளைச் சேகரிக்கவும்.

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

`all`-இன் non-vararg variant.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

எல்லா inputs-ம் settle ஆகக் காத்திருக்கிறது; அவை முடிக்கப்பட்டதோ ரத்துசெய்யப்பட்டதோ ஆகலாம். முடிவு: `Task` objects-இன் `Array`. Input காரணமாக ஒருபோதும் ரத்துசெய்யாது.

**பயன்பாட்டு நிலைகள்**

* சில தோல்வியடைந்தாலும் எல்லா cleanup அல்லது validation படிகளையும் இயக்கவும்.
* ஒவ்வொரு item-இன் வெற்றி/தோல்வியைத் தெரிவிக்கவும்.
* batch-ஐ நிறுத்தாமல் தோல்விகளைப் பரிசோதிக்கவும்.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

`all_settled`-இன் non-vararg variant.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

முதல் **முடிக்கப்பட்ட** input-இன் முடிவுடன் முடிகிறது. எல்லா inputs-ம் ரத்துசெய்யப்பட்டால் ரத்துசெய்கிறது. காலி input ரத்துசெய்கிறது.

**பயன்பாட்டு நிலைகள்**

* வேகமான வெற்றிகரமான response-ஐ எடுக்கவும்.
* பல mirrors அல்லது caches-ஐ முயற்சிக்கவும்.
* பல மாற்று signals-இல் ஒன்றுக்காகக் காத்திருக்கவும்.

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

`any`-இன் non-vararg variant.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

முதல் input **settle** ஆகும்போது முடிகிறது; அந்த input ரத்துசெய்யப்பட்டிருந்தாலும். முடிவு settle ஆன input-ஐ `Task` ஆக திருப்பித் தருகிறது. காலி input எப்போதும் நிலுவையில் இருக்கும்.

**பயன்பாட்டு நிலைகள்**

* எந்த operation முதலில் முடிந்தது என்பதைக் கண்டறியவும்; தோல்வியும் உட்பட.
* தோல்வியும் தகவலாக இருக்கும் first-to-finish pattern-ஐச் செயல்படுத்தவும்.
* நிலுவையில் உள்ள காலி race-க்கு எல்லை தேவைப்படும்போது `Cancel.timeout` உடன் இணைக்கவும்.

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

`race`-இன் non-vararg variant.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

எல்லா inputs-ம் settle ஆகக் காத்திருக்கி, முடிக்கப்பட்ட inputs-இன் எண்ணிக்கையைத் திருப்பித் தருகிறது.

**பயன்பாட்டு நிலைகள்**

* N operations-இல் எத்தனை வெற்றியடைந்தன எனத் தெரிவிக்கவும்.
* பகுதி வெற்றியை மதிப்பிடவும்.
* ஒவ்வொரு task-ஐயும் வைத்திருக்காமல் batch முடிவுகளைத் தொகுக்கவும்.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

`count`-இன் non-vararg variant.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

முதல் முடிக்கப்பட்ட input-இன் zero-based index உடன் முடிகிறது. எல்லா inputs-ம் ரத்துசெய்யப்பட்டால் ரத்துசெய்கிறது. காலி input ரத்துசெய்கிறது.

**பயன்பாட்டு நிலைகள்**

* எந்த மாற்று வெற்றியடைந்தது எனத் தெரிந்துகொள்ளவும்.
* பொருந்தும் resource அல்லது endpoint-ஐ நிலையின் அடிப்படையில் தேர்ந்தெடுக்கவும்.
* எந்த signal முதலில் trigger ஆனது எனக் கண்டறியவும்.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

`index`-இன் non-vararg variant.

<a id="timing"></a>

## நேரம்

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

`timeout` வினாடிகளுக்குக் காத்திருக்கிறது. முடிவு `timeout`. எதிர்மறை timeouts ரத்துசெய்கின்றன; பூஜ்யம் உடனடியாக `0.0` உடன் முடிகிறது.

**பயன்பாட்டு நிலைகள்**

* வேகப்படுத்துதல்: cooldowns, animation delays, retry backoff.
* timeout-க்குப் பிறகு `Task.any` உடன் fallback வழங்கவும்.
* காத்திருக்கும் task-ஐயே `Cancel.timeout` மூலம் ரத்துசெய்யவும்.
* pipeline தொடர்வதற்கு முன் தாமதப்படுத்தவும்.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

தற்போதைய deferred call queue-இன் முடிவில் முடிகிறது. முடிவு: `null`.

**பயன்பாட்டு நிலைகள்**

* தொடர்வதற்கு முன் தற்போதைய signal/callback முடிய அனுமதிக்கவும்.
* container மாற்றப்படும்போது அதற்குள் மீண்டும் நுழைவதைத் தவிர்க்கவும்.
* நீண்ட synchronous loop-ஐ பல turns ஆகப் பிரிக்கவும்.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

அடுத்த idle frame-இன் தொடக்கத்தில் முடிகிறது. முடிவு: process delta.

**பயன்பாட்டு நிலைகள்**

* ஒரு rendered frame-க்காகக் காத்திருக்கவும்.
* `_process`-இயக்கும் visuals-உடன் ஒத்திசைக்கவும்.
* tests-இல் நேர அளவீடுகள்.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

அடுத்த idle frame-இன் முடிவில் முடிகிறது. முடிவு: process delta.

**பயன்பாட்டு நிலைகள்**

* frame-க்கான எல்லா idle processing-ம் இயங்கும் வரை காத்திருக்கவும்.
* layout/animation updates settle ஆகும் வரை வேலையைத் தள்ளிப்போடவும்.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

அடுத்த physics frame-இன் தொடக்கத்தில் முடிகிறது. முடிவு: physics delta.

**பயன்பாட்டு நிலைகள்**

* physics processing-உடன் ஒத்திசைக்கவும்.
* physics-frame நேரத்தை அளவிடவும்.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

அடுத்த physics frame-இன் முடிவில் முடிகிறது. முடிவு: physics delta.

**பயன்பாட்டு நிலைகள்**

* தொடர்வதற்கு முன் physics resolution-க்காகக் காத்திருக்கவும்.
* physics callbacks-க்குப் பிறகு வரை மாற்றங்களைத் தள்ளிப்போடவும்.

<a id="results"></a>

## முடிவுகள்

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

nested `Awaitable` முடிவுகளை unwrap செய்கிறது. `0` தற்போதைய task-ஐ unwrap செய்யாமல் wrap செய்கிறது; எதிர்மறை depth ரத்துசெய்கிறது.

**பயன்பாட்டு நிலைகள்**

* ஒரு முறை `Task` திருப்பித் தருகிறது; அழைப்பவர் அதன் மதிப்பை விரும்புகிறார்.
* nested compositions-ஐத் தட்டையாக்கவும்.
* பலவகை API-ஐ இயல்பாக்கவும்.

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

worker thread-இல் resource-ஐ load செய்கிறது. Resource உடன் முடிகிறது அல்லது error ஏற்பட்டால் ரத்துசெய்கிறது.

**பயன்பாட்டு நிலைகள்**

* main thread-ஐ block செய்யாமல் scenes/resources-ஐ load செய்யவும்.
* `all` உடன் பல resources-ஐ parallel-ஆக load செய்யவும்.
* transition-க்கு முன் assets-ஐ preload செய்யவும்.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

HTTP factories ஒரே முடிவு வடிவத்தைப் பகிர்கின்றன:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

எதிர்மறை timeout ரத்துசெய்கிறது; `0` என்பது timeout இல்லை என்பதாகும். `404` போன்ற error status codes response உடன் முடிகின்றன; request தோல்விகள் மற்றும் timeouts மட்டுமே ரத்துசெய்கின்றன.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**பயன்பாட்டு நிலைகள்:** JSON/API தரவைப் பெறவும், endpoint-ஐ poll செய்யவும், file-ஐ download செய்யவும்.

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

**பயன்பாட்டு நிலைகள்:** resource உள்ளதா எனச் சரிபார்க்கவும், body-ஐ download செய்யாமல் headers-ஐப் படிக்கவும்.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**பயன்பாட்டு நிலைகள்:** form-ஐ submit செய்யவும், resource-ஐ உருவாக்கவும், JSON அனுப்பவும் (`body` ஒரு string ஆக).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**பயன்பாட்டு நிலைகள்:** resource-ஐ மாற்றவும், முழு document-ஐ upload செய்யவும்.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**பயன்பாட்டு நிலைகள்:** resource-ஐ நீக்கவும், deletion request-உடன் body அனுப்பவும்.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**பயன்பாட்டு நிலைகள்:** அனுமதிக்கப்பட்ட methods-ஐக் கண்டறியவும் (CORS-style preflight), API capabilities-ஐப் பரிசோதிக்கவும்.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**பயன்பாட்டு நிலைகள்:** resource-ஐ பகுதியாக update செய்யவும், குறைந்தபட்ச change document-ஐ அனுப்பவும்.

<a id="wait-helpers"></a>

## காத்திருப்பு உதவியாளர்கள்

இவை ஒரே அழைப்பில் ஒரு task-ஐ உருவாக்கி await செய்கின்றன. ஒவ்வொன்றும் விருப்பமான `cancel: Cancel`-ஐ கடைசி argument ஆக ஏற்கிறது. பிறகு task-ஐப் பரிசோதிக்கத் தேவையில்லாதபோது இவற்றைப் பயன்படுத்தவும்; `is_completed()` / `is_canceled()` தேவைப்படும்போது task-ஐ வெளிப்படையாக உருவாக்கவும்.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`all_v`-ஐ await செய்கிறது. முடிவு array-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`all_settled_v`-ஐ await செய்கிறது. tasks-இன் array-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`any_v`-ஐ await செய்கிறது. முதல் முடிக்கப்பட்ட முடிவை அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`race_v`-ஐ await செய்கிறது. முதல் settled task-ஐ அல்லது outer wait ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`count_v`-ஐ await செய்கிறது. முடிக்கப்பட்ட எண்ணிக்கையை அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`index_v`-ஐ await செய்கிறது. முதல் முடிக்கப்பட்ட index-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

`delay`-ஐ await செய்கிறது. delay மதிப்பை அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

`defer`-ஐ await செய்கிறது. முடிந்ததோ ரத்துசெய்யப்பட்டதோ `null`-ஐத் திருப்பித் தருகிறது; வேறுபடுத்த வேண்டுமானால் `Task.defer()`-ஐ நேரடியாகப் பயன்படுத்தவும்.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

`defer_idle_frame`-ஐ await செய்கிறது. process delta-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

`defer_idle`-ஐ await செய்கிறது. process delta-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

`defer_physics_frame`-ஐ await செய்கிறது. physics delta-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

`defer_physics`-ஐ await செய்கிறது. physics delta-ஐ அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

<a id="inspection"></a>

## பரிசோதனை

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Task settle ஆகும் வரை காத்திருக்கிறது. முடிவை அல்லது ரத்துசெய்யப்பட்டால் `null`-ஐத் திருப்பித் தருகிறது.

**பயன்பாட்டு நிலைகள்**

* signal/method முடிவைப் படிக்கவும்.
* composition-ஐ join செய்யவும்.
* timeout அல்லது external cancellation-ஐப் பயன்படுத்தவும்.

`await` உடன் பயன்படுத்தப்பட வேண்டும். Task ஏற்கனவே settle ஆகியிருந்தால், அது உடனடியாகத் திருப்பித் தரும்.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

முடிக்கப்படவோ ரத்துசெய்யப்படவோ இல்லாதபோது `true`.

**பயன்பாட்டு நிலைகள்**

* நகல் வேலைகளைத் தொடங்குவதைத் தவிர்க்கவும்.
* task-க்கு இன்னும் cancel source தேவையா என முடிவு செய்யவும்.
* tests-இல் ஆரம்ப நிலையை assert செய்யவும்.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

முடிவு கிடைக்கும்போது `true`.

**பயன்பாட்டு நிலைகள்**

* முடிக்கப்பட்ட `null` முடிவை ரத்துசெய்தலிலிருந்து வேறுபடுத்தவும்.
* விழித்த பிறகு task-ஐச் சரிபார்க்கவும்.
* batch முடிவைச் சரிபார்க்கவும்.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

task ரத்துசெய்யப்பட்டபோது `true`.

**பயன்பாட்டு நிலைகள்**

* timeout/தோல்வியைத் தெரிவிக்கவும்.
* cleanup logic-ஐ பிரிக்கவும்.
* tests-இல் ரத்துசெய்தலை assert செய்யவும்.

### Task.get_state

```gdscript
func get_state() -> int
```

`Task.STATE_*` மாறிலிகளில் ஒன்றைத் திருப்பித் தருகிறது.

**பயன்பாட்டு நிலைகள்**

* logging மற்றும் diagnostics.
* இரண்டு pending நிலைகளையும் வேறுபடுத்துதல்.
* state-ஐ serialize செய்யும் protocol code.

### Task.get_name

```gdscript
func get_name() -> StringName
```

`&"Task.delay"` போன்ற debug name-ஐத் திருப்பித் தருகிறது. பெயர் தனித்துவமானது அல்ல.

**பயன்பாட்டு நிலைகள்**

* log messages.
* debugger labels.
* test assertions.
