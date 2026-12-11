[ஆவணக் குறியீட்டுக்குத் திரும்பு](index.md)

<a id="concepts"></a>

# கருத்துகள்

இந்தப் பக்கம் API-க்குப் பின்னால் உள்ள மாதிரியை விளக்குகிறது. ஒவ்வொரு முறைக்குமான விவரங்களுக்கு
[Task குறிப்பு](reference-task.md) மற்றும் [Cancel குறிப்பு](reference-cancel.md) பார்க்கவும்.

## Awaitable

`Awaitable` என்பது குறைந்தபட்ச இடைமுகம்:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` ஐ `await` உடன் அழைக்க வேண்டும். இது திருப்பித் தருகிறது:

* செயல்பாடு **நிறைவடைந்தால்** அதன் முடிவை;
* செயல்பாடு **ரத்து செய்யப்பட்டால்** `null`.

`Task` முதன்மைச் செயலாக்கம். `Awaitable` ஐ நேரடியாகச் செயல்படுத்த வேண்டாம்; அதற்குப் பதிலாக
[CustomTask](reference-custom.md) இலிருந்து வழிப்பிறப்பு செய்யவும்.

<a id="task-lifecycle"></a>

## Task வாழ்க்கைச்சுழற்சி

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

`Task` எப்போதும் சரியாக ஒரு நிலையில் இருக்கும்:

| மாறிலி | மதிப்பு | பொருள் | இறுதி |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | இன்னும் முடிவு இல்லை, எந்த அழைப்பாளரும் காத்திருக்கவில்லை. | இல்லை |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | இன்னும் முடிவு இல்லை, குறைந்தது ஒரு அழைப்பாளர் `wait()` இல் உள்ளார். | இல்லை |
| `Task.STATE_COMPLETED` | 2 | முடிவு கிடைக்கிறது. | ஆம் |
| `Task.STATE_CANCELED` | 3 | முடிவு இல்லை. | ஆம் |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

நிறைவு அல்லது ரத்து செய்யப்பட்ட பிறகு, ஒரு பணி மீண்டும் ஒருபோதும் மாறாது. `await task.wait(...)` க்குப் பிறகு, அந்தப் பணி எப்போதும் நிறைவடைந்ததாகவோ ரத்து செய்யப்பட்டதாகவோ இருக்கும்.

<a id="reading-the-result"></a>

### முடிவைப் படித்தல்

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

நிறைவடைந்த பணி முறையாகவே `null` திருப்பித் தரலாம். `null` செல்லுபடியாகும் முடிவாக இருக்கும்போது, await செய்த பிறகு எப்போதும் `is_completed()` / `is_canceled()` சரிபார்க்கவும். `all_settled()` க்கும் இதுவே பொருந்தும்; அது மூல மதிப்புகளுக்குப் பதிலாக `Task` பொருட்களின் வரிசையைத் திருப்பித் தருகிறது.

<a id="inspection"></a>

### ஆய்வு

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

இரு நிலுவை மாறிலிகளுடனும் கைமுறையாக ஒப்பிடுவதற்குப் பதிலாக `is_pending()` ஐப் பயன்படுத்தவும்.

<a id="cancellation"></a>

## ரத்து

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

`Cancel` என்பது ஒரு வழி கோரிக்கை:

```text
pending -> requested (terminal)
```

இது கூட்டுறவு அடிப்படையிலானது. ஒரு பணி `wait()` க்கு அனுப்பப்பட்ட cancel ஐக் கவனிக்கிறது:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

cancel பணி நிலுவையில் இருக்கும்போது ரத்தைக் கோரும்போது:

1. `wait()` `null` திருப்பித் தருகிறது.
2. பணியின் நிலை `STATE_CANCELED` ஆகிறது.
3. பணி வைத்திருக்கும் எந்த வளங்களும் இறுதி செய்யப்படுகின்றன.

பணி ஏற்கனவே நிறைவடைந்திருந்தால், ஏற்கனவே கோரப்பட்ட cancel ஐ அனுப்பினாலும் முடிவு நிராகரிக்கப்படாது; `wait()` சேமிக்கப்பட்ட முடிவை உடனே திருப்பித் தரும்.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### ரத்து என்பது காத்திருப்பின் ஒரு பகுதி மட்டுமல்ல, பணியின் ஒரு பகுதி

காத்திருப்பை ரத்து செய்வது பணியையும் ரத்து செய்கிறது. இது வேண்டுமென்றே செய்யப்பட்டது: ரத்து செய்யப்பட்ட `Task` என்பது பிற பணிகள் கவனிக்கக்கூடிய தீர்ந்த மதிப்பு. மேலும், ஒரு பணியின் காத்திருப்பு ரத்து செய்யப்பட்ட பிறகு அதை மீண்டும் பயன்படுத்தக்கூடாது.

<a id="combining-cancellation-sources"></a>

### ரத்து மூலங்களை இணைத்தல்

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

காலியான `Cancel.merged()` ஏற்கனவே கோரப்பட்டதாகும். ஏதேனும் உள்ளீடு கோரப்பட்டவுடன் `Cancel.merged(a, b)` கோரப்பட்டதாகும்.

<a id="propagating-cancellation-through-a-chain"></a>

### சங்கிலி வழியாக ரத்தைப் பரப்புதல்

ஒரு பணி மற்றொரு பணிக்காகக் காத்திருக்கும்போது, பெற்றோர் தீரும்போது குழந்தையை நிறுத்த வேண்டுமெனில், `CustomTask.get_cascade_cancel()` ஐப் பயன்படுத்தவும்:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

திருப்பித் தரப்படும் cancel பெற்றோர் **நிறைவடையும்போது** அல்லது **ரத்து செய்யப்படும்போது** கோரப்படும். ஒரு கூட்டமைப்பின் ஒரு கிளை மட்டும் தேவைப்படும்போது குழந்தைக் காத்திருப்புகள் அநாதையாவதை இது தடுக்கிறது.

மற்றொரு `CustomTask` க்காகக் காத்திருக்கும் தனிப்பயன் பணிக்கு, `wait()` க்குப் பதிலாக `temporary_wait(self)` / `temporary_release(self)` ஐப் பயன்படுத்தவும். [தனிப்பயன் பணிகள் மற்றும் cancel-கள்](reference-custom.md) பார்க்கவும்.

<a id="task-sources"></a>

## Task மூலங்கள்

<a id="completed-canceled-and-never"></a>

### நிறைவு, ரத்து மற்றும் ஒருபோதும்

| தொழிற்சாலை | நிலை | முடிவு |
| --- | --- | --- |
| `Task.completed(value)` | நிறைவு | `value` |
| `Task.canceled()` | ரத்து | `null` |
| `Task.never()` | நிலுவை | `Cancel` இல்லாமல் ஒருபோதும் நிறைவடையாது |
| `Task.with_operators()` | நிலுவை | திருப்பித் தரப்படும் callable-களால் தீர்க்கப்படும் |

`Task.with_operators()` `[task, complete, cancel]` ஐத் திருப்பித் தருகிறது. `complete` அல்லது `cancel` இல் சரியாக ஒன்றை மட்டும் ஒருமுறை அழைக்கவும்.

<a id="methods-and-coroutines"></a>

### முறைகள் மற்றும் coroutine-கள்

`Task.from_method` / `from_method_name` முறையை அழைத்து அதன் திருப்பு மதிப்பை முடிவாகப் பயன்படுத்தும். ஒரு முறை coroutine ஆக இருக்கலாம் (அதன் உள்ளே `await` பயன்படுத்தவும்).

முறை அதன் கடைசி argument ஆக ஒரு கூடுதல் `Callable` ஐ ஏற்றுக்கொண்டால், பணி அதன் ரத்து callable ஐ அனுப்பும்:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Bound வகைகள் வழங்கப்பட்ட argument-களை முன்னால் சேர்க்கின்றன:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### சிக்னல்கள்

சிக்னலால் ஆதரிக்கப்படும் பணி அடுத்த உமிழ்வில் நிறைவடையும். அதன் முடிவு சிக்னல் argument-களின் `Array` ஆகும்:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

வடிகட்டப்பட்ட வகைகள் பொருந்தும் உமிழ்வுக்காகக் காத்திருக்கும்:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* வடிகட்டி அளவு சிக்னல் argument எண்ணிக்கையுடன் பொருந்த வேண்டும்.
* `Task.SKIP` / `Cancel.SKIP` அந்த argument-க்கு எந்த மதிப்பையும் பொருத்தும்.
* வடிகட்டிகள் இல்லாவிட்டால், முதல் உமிழ்வு வெல்லும்.

<a id="delay-and-frame-boundaries"></a>

### தாமதம் மற்றும் frame எல்லைகள்

| தொழிற்சாலை | நிறைவடையும் நேரம் | முடிவு |
| --- | --- | --- |
| `Task.delay(t)` | `t` விநாடிகளுக்குப் பிறகு | `t` |
| `Task.defer()` | தற்போதைய deferred வரிசையின் முடிவு | `null` |
| `Task.defer_idle_frame()` | அடுத்த idle frame தொடக்கம் | process டெல்டா |
| `Task.defer_idle()` | அடுத்த idle frame முடிவு | process டெல்டா |
| `Task.defer_physics_frame()` | அடுத்த physics frame தொடக்கம் | physics டெல்டா |
| `Task.defer_physics()` | அடுத்த physics frame முடிவு | physics டெல்டா |

`Task.delay` எதிர்மறை timeout உடன் ரத்து செய்யப்பட்ட பணியைத் திருப்பித் தரும்; பூஜ்யம் உடனடியாக `0.0` உடன் நிறைவடையும். `ignore_pause` மற்றும் `ignore_time_scale` அடிப்படை `SceneTreeTimer` க்கு அனுப்பப்படும்.

<a id="resource-loads-and-http"></a>

### வள ஏற்றுதல்கள் மற்றும் HTTP

`Task.load` ஒரு worker thread ஐப் பயன்படுத்தி ஏற்றப்பட்ட resource உடன் நிறைவடையும். `Task.http_*` `HTTPRequest` ஐப் பயன்படுத்தி முடிவு dictionary உடன் நிறைவடையும்:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

இரண்டும் தோல்வியில் ரத்தாகும். `404` போன்ற HTTP error status code-கள் response body உடன் இன்னும் நிறைவடையும்; request தோல்விகள் மற்றும் timeout-கள் மட்டுமே பணியை ரத்து செய்யும்.

<a id="composition-semantics"></a>

## கூட்டமைப்பு நடத்தை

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

**அனைத்து** உள்ளீடுகளும் நிறைவடையும்போது நிறைவடையும். முடிவு உள்ளீட்டு வரிசையில் ஒரு `Array`. ஏதேனும் உள்ளீடு ரத்தானால் ரத்தாகும். காலி உள்ளீடு `[]` உடன் நிறைவடையும்.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

**அனைத்து** உள்ளீடுகளும் தீரும்போது நிறைவடையும்; அவை நிறைவடைந்ததோ ரத்து செய்யப்பட்டதோ ஆக இருக்கலாம். முடிவு `Task` பொருட்களின் `Array`. காலி உள்ளீடு `[]` உடன் நிறைவடையும்.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

**முதல் நிறைவடைந்த** உள்ளீட்டின் முடிவுடன் நிறைவடையும். எல்லா உள்ளீடுகளும் ரத்தானால் ரத்தாகும். காலி உள்ளீடு உடனடியாக ரத்தாகும்.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

**ஏதேனும்** உள்ளீடு தீரும்போது நிறைவடையும்; ரத்து செய்யப்பட்ட உள்ளீடும் அடங்கும். முடிவு தீர்ந்த உள்ளீடு ஒரு `Task` ஆக, அதன் மூல மதிப்பாக அல்ல. காலி உள்ளீடு எப்போதும் நிலுவையில் இருக்கும்.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

`any` இலிருந்து வேறுபாடு: `any` **நிறைவடைந்த** மதிப்புக்காகக் காத்திருக்கும், எல்லாம் ரத்தாகும் வரை ரத்து செய்யப்பட்ட உள்ளீடுகளைப் புறக்கணிக்கும்; `race` முதல் **தீர்ந்த** உள்ளீட்டை ஏற்றுக்கொள்ளும், அது ரத்து செய்யப்பட்டதாக இருந்தாலும்.

<a id="count-and-index"></a>

### count மற்றும் index

`count` எல்லா உள்ளீடுகளும் தீர்ந்த பிறகு நிறைவடைந்த உள்ளீடுகளின் எண்ணிக்கையுடன் நிறைவடையும். `index` முதல் நிறைவடைந்த உள்ளீட்டின் பூஜ்ஜிய அடிப்படை index உடன் நிறைவடையும்; எல்லா உள்ளீடுகளும் ரத்தானால் ரத்தாகும்.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### காலி உள்ளீட்டுச் சுருக்கம்

| தொழிற்சாலை | காலி உள்ளீட்டு நடத்தை |
| --- | --- |
| `all` | `[]` உடன் நிறைவடையும் |
| `all_settled` | `[]` உடன் நிறைவடையும் |
| `any` | ரத்து |
| `race` | எப்போதும் நிலுவை |
| `count` | `0` உடன் நிறைவடையும் |
| `index` | ரத்து |
| `Cancel.merged` | உடனடியாகக் கோரப்படும் |

<a id="init-normalization"></a>

## INIT இயல்பாக்கம்

`Task.from(...)` அதன் argument-களை இந்த முன்னுரிமையுடன் இயல்பாக்குகிறது. கீழே உள்ள வரிசைகளுக்குக் குறைந்த முன்னுரிமை.

| INIT | அனுப்புதல் |
| --- | --- |
| `Object, String, Array` | முறை இருந்தால் `from_bound_method_name`; இல்லையெனில் சிக்னல் இருந்தால் `from_filtered_signal_name` |
| `Object, String` | முறை இருந்தால் `from_method_name`; இல்லையெனில் சிக்னல் இருந்தால் `from_signal_name` |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | பணியைச் சுற்றி வைக்கும்; ஏற்கனவே ரத்து செய்யப்பட்ட பணி ரத்து செய்யப்பட்டதாகும் |
| `Object` | `wait()` இருந்தால் `from_method_name(object, &"wait")`; இல்லையெனில் `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| சாதாரண மதிப்பு | `completed(value)` |

`Task.then(...)` அதே கருத்தைப் பயன்படுத்துகிறது, ஆனால் தொடர்புடைய `then_*` முறைகளுக்கு அனுப்புகிறது.

`Cancel.from(...)` அதன் சொந்த இயல்பாக்கத்தைக் கொண்டுள்ளது:

| INIT | அனுப்புதல் |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | அதைச் சுற்றி வைக்கும்; ஏற்கனவே கோரப்பட்ட cancel கோரப்பட்டதாகும் |
| `Object` | `from_signal_name(object, &"completed")` |
| காலி | `canceled()` |
| வேறு எதுவும் | கோரப்பட்ட cancel (மற்றும் ஒரு பிழைச் செய்தி) |

<a id="monitoring-and-deadlocks"></a>

## கண்காணிப்பு மற்றும் முட்டுக்கட்டைகள்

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

எப்போதும் காத்திருக்கக்கூடிய தனிப்பயன் பணிகள் மற்றும் cancel-கள் `MonitoredCustomTask` / `MonitoredCustomCancel` இலிருந்து வழிப்பிறப்பு செய்து `is_indefinitely_pending()` ஐச் செயல்படுத்த வேண்டும்.

add-on ஒவ்வொரு frame-க்கும் ஒருமுறை நிலுவையில் உள்ள கண்காணிக்கப்பட்ட பொருட்களைச் சரிபார்க்கிறது. `is_indefinitely_pending()` `godot_task/monitor/confirm_frames` தொடர்ச்சியான சரிபார்ப்புகளில் (இயல்புநிலை `2`) `true` திருப்பிய பிறகே முட்டுக்கட்டை உறுதிசெய்யப்படும். உறுதிசெய்யப்பட்டால்:

* கண்காணிக்கப்பட்ட பணி `release_cancel()` மூலம் ரத்து செய்யப்படும்;
* கண்காணிக்கப்பட்ட cancel `request()` மூலம் கோரப்படும்.

கண்டறிதலுக்குப் பிறகு, முட்டுக்கட்டையில் உள்ள பணியைச் சார்ந்த பணிகளைத் தீர்க்க, monitor அதே frame-இல் `godot_task/monitor/max_recursion` வரை தொடர்ச்சி patrol-களை இயக்கலாம்.

கண்காணிப்பு `godot_task/monitor/*` project setting-களால் கட்டுப்படுத்தப்படுகிறது. இது பிழைகளுக்கான பாதுகாப்பு வலை; சாதாரண control-flow வழிமுறை அல்ல.

<a id="errors-and-debug-settings"></a>

## பிழைகள் மற்றும் debug அமைப்புகள்

தொழிற்சாலை முறைகள் தங்கள் உள்ளீடுகளைச் சரிபார்க்கின்றன. பிழையில், add-on செய்தியை அச்சிடும் (`godot_task/debug/suppress_error_message` இயக்கப்பட்டிருந்தால் தவிர) மற்றும் throw செய்வதற்குப் பதிலாக ரத்து செய்யப்பட்ட task/cancel ஐத் திருப்பித் தரும்.

கடுமையான முறை மற்றும் சிக்னல் சரிபார்ப்பு கையொப்பங்களை முன்கூட்டியே நிராகரிக்கலாம்:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## உள் வகுப்புகள்

பெயர்கள் அடிக்கோடுடன் தொடங்கும் வகுப்புகளும் கோப்புகளும் (எடுத்துக்காட்டாக `_Autoload.gd`, `_Completed.gd`, `_From*.gd`) செயலாக்க விவரங்கள். பொதுத் தொழிற்சாலைகளையும் நீட்டிப்பு அடிப்படைகளையும் பயன்படுத்தவும்.
