[ஆவண அட்டவணைக்குத் திரும்பு](index.md)

<a id="recipes"></a>

# செய்முறைகள்

பொதுவான சூழ்நிலைகளுக்கான குறிப்பிட்ட வடிவங்கள். கையொப்பங்கள் மற்றும் முழு நடத்தைக்கு, [Task குறிப்பு](reference-task.md) மற்றும் [Cancel குறிப்பு](reference-cancel.md) பார்க்கவும்.

<a id="wrap-a-method-or-coroutine"></a>

## ஒரு மெத்தட் அல்லது கோரூட்டீனை மடக்கவும்

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

மெத்தட் எந்த ஆர்குமெண்டுகளையும் எடுக்காதபோது `Task.from_method_name(self, &"load_level")` பயன்படுத்தவும்.

<a id="wrap-a-one-shot-signal"></a>

## ஒரு முறை மட்டும் ஏற்படும் சிக்னலை மடக்கவும்

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

முடிவு சிக்னல் ஆர்குமெண்டுகளின் அணியாகும். ஒரு டைம்-அவுட்டை நிறைவடைந்த சிக்னலிலிருந்து வேறுபடுத்த வேண்டுமெனில், task-இன் நிலையைச் சரிபார்க்கவும்.

<a id="wait-for-a-specific-signal-argument"></a>

## குறிப்பிட்ட சிக்னல் ஆர்குமெண்டுக்காகக் காத்திருக்கவும்

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## ஒரு மெத்தட்டுக்கு ரத்துசெய்தலை வழங்கவும்

ஒரு மெத்தட் ஒரு கூடுதல் `Callable` ஆர்குமெண்டை ஏற்கலாம். Task-ஐ ரத்துசெய்ய அதை அழைக்கவும்.

```gdscript
var ready := false

func wait_until_ready(cancel: Callable) -> bool:
	while not ready:
		if cancel.is_valid():
			cancel.call()
			return false
		await get_tree().process_frame
	return true

var succeeded: Variant = await Task
	.from_method_name(self, &"wait_until_ready")
	.wait(Cancel.timeout(10.0))
```

<a id="run-independent-work-in-parallel"></a>

## சுயாதீன வேலைகளை இணையாக இயக்கவும்

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` விரைவாகத் தோல்வியடையும்: ஒரு உள்ளீடு ரத்துசெய்தால், மொத்த task-ம் ரத்துசெய்யப்படும். ஒவ்வொரு உருப்படியும் முயற்சிக்கப்பட வேண்டுமெனில் `all_settled` பயன்படுத்தவும்.

<a id="run-everything-and-inspect-each-outcome"></a>

## எல்லாவற்றையும் இயக்கி ஒவ்வொரு முடிவையும் ஆய்வு செய்யவும்

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([
	Task.from_method_name(self, &"validate_a"),
	Task.from_method_name(self, &"validate_b"),
	Task.from_method_name(self, &"validate_c"),
])

for task: Task in tasks:
	if task.is_canceled():
		print("validation failed")
```

<a id="use-the-fastest-successful-result"></a>

## வேகமான வெற்றிகரமான முடிவைப் பயன்படுத்தவும்

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any`, அவை அனைத்தும் ரத்துசெய்யப்படும் வரை ரத்துசெய்யப்பட்ட உள்ளீடுகளைப் புறக்கணிக்கும்.

<a id="detect-the-first-settled-operation"></a>

## முதலில் தீர்ந்த செயல்பாட்டைக் கண்டறியவும்

தோல்வியும் ஒரு முடிவாக இருக்கும்போது `race` பயன்படுத்தவும். வெற்றியாளர் ஒரு `Task` ஆகத் திருப்பித் தரப்படும்.

```gdscript
var winner: Variant = await Task.wait_race_v([
	Task.from_method_name(self, &"connect_primary"),
	Task.from_method_name(self, &"connect_backup"),
])

if winner.is_completed():
	print("connected")
else:
	print("the first attempt failed")
```

<a id="add-a-timeout-to-any-wait"></a>

## எந்தக் காத்திருப்புக்கும் டைம்-அவுட் சேர்க்கவும்

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

task-ஐயே ரத்துசெய்யப்பட்டதா எனத் தெரிந்துகொள்ள வேண்டுமெனில், இதை `Task.any(task, Task.delay(t))`-ஐ விட முன்னுரிமைக் கொடுக்கவும்.

<a id="cancel-a-whole-chain"></a>

## முழுச் சங்கிலியையும் ரத்துசெய்யவும்

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"))

var task := Task
	.from_method_name(self, &"request_data")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")

var result: Variant = await task.wait(cancel)
```

Cancel கோரிக்கை அனுப்பும்போது, மொத்த task ரத்துசெய்யப்படும், மேலும் கேஸ்கேட் நிலுவையில் உள்ள குழந்தைக் காத்திருப்புகளை நிறுத்தும்.

<a id="sequence-ui-steps"></a>

## UI படிகளை வரிசைப்படுத்தவும்

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

மெதுவான இயக்கத்தின் போதோ இடைநிறுத்தப்பட்ட ட்ரீயின் போதோ UI அனிமேட் செய்ய வேண்டுமெனில், `ignore_time_scale = true` பயன்படுத்தவும்:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## வேலையை பிரேம்களுக்கு இடையே பரப்பவும்

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

வேலை தற்போதைய கால்பேக்கை விட்டு வெளியேற வேண்டும் மட்டுமே எனில், `defer()`-ம் வேலை செய்யும்.

<a id="flatten-a-task-returning-method"></a>

## Task திருப்பித் தரும் மெத்தட்டைத் தட்டையாக்கவும்

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

`unwrap` இல்லாமல், முடிவு உள்ளேயுள்ள `Task` ஆகும்.

<a id="build-a-task-from-configuration"></a>

## கட்டமைப்பிலிருந்து task உருவாக்கவும்

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` எளிய மதிப்புகள், கால்பேக்குகள், சிக்னல்கள், ஆப்ஜெக்ட்கள் மற்றும் கூட்டு அணிகளை ஏற்கிறது. [INIT இயல்பாக்கம்](concepts.md#init-normalization) பார்க்கவும்.

<a id="bridge-a-callback-api"></a>

## கால்பேக் API-ஐ இணைக்கவும்

```gdscript
func request_from_server() -> Task:
	var opers := Task.with_operators()
	var task: Task = opers[0]
	var complete: Callable = opers[1]
	var cancel: Callable = opers[2]

	server.finished.connect(func(data): complete.call(data), CONNECT_ONE_SHOT)
	server.failed.connect(func(): cancel.call(), CONNECT_ONE_SHOT)
	server.request()

	return task
```

<a id="retry-with-backoff"></a>

## பேக்ஆஃபுடன் மீண்டும் முயலவும்

```gdscript
func retry(attempts: int, operation: Callable) -> Task:
	var task := Task.from_method(operation)
	for attempt: int in attempts - 1:
		task = task.then_method(func(value: Variant) -> Variant:
			return value).then_method(func(value: Variant) -> Variant:
				# This example only retries on cancellation.
				return value)
	return task
```

உற்பத்தி மட்டத்திலான மீண்டும் முயற்சிக்கு பொதுவாக வெளிப்படையான முடிவு ஆய்வு தேவை. மீண்டும் முயற்சி சுழற்சியை ஒரு சாதாரண கோரூட்டீனில் வைத்து, ஒவ்வொரு முயற்சிக்கும் task-களைப் பயன்படுத்தவும்:

```gdscript
func retry(attempts: int, operation: Callable, cancel: Cancel = null) -> Variant:
	for attempt: int in attempts:
		var task := Task.from_method(operation)
		var result: Variant = await task.wait(cancel)
		if task.is_completed():
			return result
		await Task.wait_delay(0.5 * (attempt + 1))
	return null
```

<a id="migrate-callback-nesting"></a>

## கால்பேக் உள்ளமைவை இடமாற்றவும்

முன்பு:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

பின்பு:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## தனிப்பயன் நிகழ்வு வகுப்பு

கால்பேக் இணைப்பு போதாதபோது, `CustomTask` அல்லது `CustomCancel` பயன்படுத்தவும். முழுமையான எடுத்துக்காட்டுகளுக்கு [தனிப்பயன் Task-கள் மற்றும் Cancel-கள்](reference-custom.md) பார்க்கவும்.

<a id="distinguish-completion-from-cancellation"></a>

## நிறைவை ரத்துசெய்தலிலிருந்து வேறுபடுத்தவும்

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## சிக்கிய தனிப்பயன் task-ஐத் தவிர்க்கவும்

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

தனிப்பயன் task-களுக்கு, `MonitoredCustomTask`-இலிருந்து வழிப்பிறப்பு செய்து `is_indefinitely_pending()`-ஐச் செயல்படுத்தவும்; [கண்காணிப்பு](concepts.md#monitoring-and-deadlocks) பார்க்கவும்.
