[Kembali ke indeks dokumentasi](index.md)

<a id="recipes"></a>

# Resipi

Corak konkrit untuk situasi biasa. Untuk tandatangan dan tingkah laku penuh, lihat [Rujukan Task](reference-task.md) dan [Rujukan Cancel](reference-cancel.md).

<a id="wrap-a-method-or-coroutine"></a>

## Balut kaedah atau coroutine

```gdscript
func load_level(path: String) -> Node:
	var packed: Variant = await Task.load(path, &"PackedScene").wait()
	return (packed as PackedScene).instantiate()

var level: Variant = await Task
	.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
	.wait()
```

Gunakan `Task.from_method_name(self, &"load_level")` apabila kaedah tidak mengambil sebarang argumen.

<a id="wrap-a-one-shot-signal"></a>

## Balut isyarat sekali sahaja

```gdscript
func wait_for_animation(player: AnimationPlayer, name: StringName) -> Variant:
	player.play(name)
	return await Task.from_signal(player.animation_finished).wait(Cancel.timeout(5.0))
```

Hasilnya ialah tatasusunan argumen isyarat. Semak keadaan tugasan jika anda perlu membezakan tamat masa daripada isyarat yang telah selesai.

<a id="wait-for-a-specific-signal-argument"></a>

## Tunggu argumen isyarat tertentu

```gdscript
signal item_added(id: String, count: int)

# Wait for the first "sword" addition, ignoring the count.
var task := Task.from_filtered_signal_name(self, &"item_added", "sword", Task.SKIP)
var args: Variant = await task.wait()
```

<a id="provide-cancellation-to-a-method"></a>

## Sediakan pembatalan untuk kaedah

Sesuatu kaedah boleh menerima satu argumen `Callable` tambahan. Panggilnya untuk membatalkan tugasan.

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

## Jalankan kerja bebas secara selari

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
	Task.delay(0.25),
])
```

`all` gagal pantas: jika satu input dibatalkan, agregat dibatalkan. Gunakan `all_settled` apabila setiap item mesti dicuba.

<a id="run-everything-and-inspect-each-outcome"></a>

## Jalankan semuanya dan periksa setiap hasil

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

## Gunakan hasil berjaya terpantas

```gdscript
var data: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data", [], 5.0),
	Task.http_get("https://backup.example/data", [], 5.0),
])
```

`any` mengabaikan input yang dibatalkan sehingga kesemuanya dibatalkan.

<a id="detect-the-first-settled-operation"></a>

## Kenal pasti operasi pertama yang dimuktamadkan

Gunakan `race` apabila kegagalan juga merupakan hasil. Pemenang dikembalikan sebagai `Task`.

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

## Tambah tamat masa pada mana-mana penantian

```gdscript
var task := Task.from_signal_name(self, &"server_ready")
var result: Variant = await task.wait(Cancel.timeout(10.0))

if task.is_canceled():
	push_warning("server did not become ready")
```

Utamakan ini berbanding `Task.any(task, Task.delay(t))` apabila anda perlu mengetahui bahawa tugasan itu sendiri telah dibatalkan.

<a id="cancel-a-whole-chain"></a>

## Batalkan seluruh rantaian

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

Apabila pembatalan diminta, tugasan agregat dibatalkan dan kaskad menghentikan penantian anak yang masih tertunda.

<a id="sequence-ui-steps"></a>

## Jujukan langkah UI

```gdscript
await Task.wait_delay(0.2)
label.text = "Loading..."
await Task.wait_delay(0.5)
label.text = "Ready"
```

Gunakan `ignore_time_scale = true` apabila UI mesti beranimasi semasa gerak perlahan atau pokok yang dijeda:

```gdscript
await Task.wait_delay(0.2, true, true)
```

<a id="spread-work-across-frames"></a>

## Sebarkan kerja merentas bingkai

```gdscript
for index: int in items.size():
	process_item(items[index])
	if index % 100 == 99:
		await Task.wait_defer_idle_frame()
```

`defer()` juga berfungsi apabila kerja hanya perlu meninggalkan callback semasa.

<a id="flatten-a-task-returning-method"></a>

## Ratakan kaedah yang mengembalikan tugasan

```gdscript
func load_config() -> Task:
	return Task.from_method_name(self, &"read_config")

var config: Variant = await Task
	.from_method_name(self, &"load_config")
	.unwrap()
	.wait()
```

Tanpa `unwrap`, hasilnya ialah `Task` dalaman.

<a id="build-a-task-from-configuration"></a>

## Bina tugasan daripada konfigurasi

```gdscript
var spec: Array = [self, &"play", ["intro"]]
var task := Task.from_v(spec)
```

`Task.from` menerima nilai biasa, callable, isyarat, objek dan tatasusunan komposit. Lihat [Penormalan INIT](concepts.md#init-normalization).

<a id="bridge-a-callback-api"></a>

## Jambatani API callback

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

## Cuba semula dengan backoff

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

Cubaan semula dalam produksi biasanya memerlukan pemeriksaan hasil secara eksplisit. Kekalkan gelung cubaan semula dalam coroutine biasa dan gunakan tugasan untuk setiap percubaan:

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

## Migrasikan penyarangan callback

Sebelum:

```gdscript
load_level(func(level):
	load_player(func(player):
		load_ui(func(ui):
			start(level, player, ui))))
```

Selepas:

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.from_method_name(self, &"load_level"),
	Task.from_method_name(self, &"load_player"),
	Task.from_method_name(self, &"load_ui"),
])
start(results[0], results[1], results[2])
```

<a id="custom-event-class"></a>

## Kelas peristiwa tersuai

Apabila jambatan callback tidak mencukupi, gunakan `CustomTask` atau `CustomCancel`. Lihat [Tugasan dan pembatalan tersuai](reference-custom.md) untuk contoh lengkap.

<a id="distinguish-completion-from-cancellation"></a>

## Bezakan penyempurnaan daripada pembatalan

```gdscript
var result: Variant = await task.wait(cancel)
match task.get_state():
	Task.STATE_COMPLETED:
		print("result: ", result)
	Task.STATE_CANCELED:
		print("canceled")
```

<a id="avoid-a-stuck-custom-task"></a>

## Elakkan tugasan tersuai tersekat

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

Untuk tugasan tersuai, terbitkan daripada `MonitoredCustomTask` dan laksanakan `is_indefinitely_pending()`; lihat [Pemantauan](concepts.md#monitoring-and-deadlocks).
