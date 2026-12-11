[Kembali ke indeks dokumentasi](index.md)

<a id="task-reference"></a>

# Rujukan Task

`Task` ialah `Awaitable` yang mewakili nilai yang ditentukan pada masa hadapan dengan
sumber pembatalan koperatif. Lihat [Konsep](concepts.md) untuk model keadaan.

```gdscript
var result: Variant = await task.wait(cancel)
```

Selepas `wait()` kembali, task sentiasa selesai atau dibatalkan. Task yang selesai
mengembalikan keputusannya; task yang dibatalkan mengembalikan `null`.

<a id="constants"></a>

## Pemalar

| Pemalar | Tujuan |
| --- | --- |
| `Task.STATE_PENDING` | Menunggu, tiada penunggu. |
| `Task.STATE_PENDING_WITH_WAITERS` | Menunggu, sekurang-kurangnya satu penunggu. |
| `Task.STATE_COMPLETED` | Selesai; keputusan tersedia. |
| `Task.STATE_CANCELED` | Dibatalkan; tiada keputusan. |
| `Task.SKIP` | Wildcard untuk argumen isyarat yang ditapis. |

<a id="method-index"></a>

## Indeks kaedah

| Kaedah | Pulangan | Kes penggunaan biasa |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | Balut nilai yang diketahui. |
| [canceled](#taskcanceled) | `Task` | Mewakili kegagalan atau pembatalan segera. |
| [never](#tasknever) | `Task` | Kekalkan cabang dalam keadaan menunggu sehingga pembatalan tiba. |
| [with_operators](#taskwith_operators) | `Array` | Jambatan penyelesaian callback/manual. |
| [from_method_name](#taskfrom_method_name) | `Task` | Tunggu kaedah atau coroutine mengikut nama. |
| [from_method](#taskfrom_method) | `Task` | Tunggu `Callable` atau lambda. |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | Tunggu kaedah bernama dengan argumen tetap. |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | Sama, dengan argumen dalam array. |
| [from_bound_method](#taskfrom_bound_method) | `Task` | Tunggu callable dengan argumen tetap. |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | Sama, dengan argumen dalam array. |
| [from_signal_name](#taskfrom_signal_name) | `Task` | Tunggu isyarat bernama. |
| [from_signal](#taskfrom_signal) | `Task` | Tunggu nilai `Signal`. |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | Tunggu pancaran isyarat yang sepadan. |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | Sama, dengan penapis dalam array. |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | Tunggu `Signal` yang sepadan. |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | Sama, dengan penapis dalam array. |
| [from](#taskfrom) | `Task` | Normalkan nilai INIT dinamik. |
| [from_v](#taskfrom_v) | `Task` | Sama, dengan INIT dalam array. |
| [then_method_name](#taskthen_method_name) | `Task` | Teruskan dengan kaedah bernama. |
| [then_method](#taskthen_method) | `Task` | Teruskan dengan callable. |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | Teruskan dengan kaedah bernama terikat. |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | Sama, dengan argumen dalam array. |
| [then_bound_method](#taskthen_bound_method) | `Task` | Teruskan dengan callable terikat. |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | Sama, dengan argumen dalam array. |
| [then](#taskthen) | `Task` | Normalkan kesinambungan dinamik. |
| [then_v](#taskthen_v) | `Task` | Sama, dengan kesinambungan dalam array. |
| [all](#taskall) | `Task` | Tunggu semua keputusan. |
| [all_v](#taskall_v) | `Task` | Sama, dengan array. |
| [all_settled](#taskall_settled) | `Task` | Tunggu semua hasil akhir. |
| [all_settled_v](#taskall_settled_v) | `Task` | Sama, dengan array. |
| [any](#taskany) | `Task` | Tunggu keputusan pertama yang selesai. |
| [any_v](#taskany_v) | `Task` | Sama, dengan array. |
| [race](#taskrace) | `Task` | Tunggu task pertama yang mencapai keadaan akhir. |
| [race_v](#taskrace_v) | `Task` | Sama, dengan array. |
| [count](#taskcount) | `Task` | Kira input yang selesai. |
| [count_v](#taskcount_v) | `Task` | Sama, dengan array. |
| [index](#taskindex) | `Task` | Indeks input pertama yang selesai. |
| [index_v](#taskindex_v) | `Task` | Sama, dengan array. |
| [delay](#taskdelay) | `Task` | Tidur selama beberapa saat. |
| [defer](#taskdefer) | `Task` | Sambung semula pada penghujung baris gilir tertunda. |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | Sambung semula pada permulaan bingkai melahu seterusnya. |
| [defer_idle](#taskdefer_idle) | `Task` | Sambung semula pada penghujung bingkai melahu seterusnya. |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | Sambung semula pada permulaan bingkai fizik seterusnya. |
| [defer_physics](#taskdefer_physics) | `Task` | Sambung semula pada penghujung bingkai fizik seterusnya. |
| [unwrap](#taskunwrap) | `Task` | Ratak keputusan awaitable bersarang. |
| [load](#taskload) | `Task` | Muatkan sumber pada thread pekerja. |
| [http_get](#taskhttp_get) | `Task` | HTTP GET. |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD. |
| [http_post](#taskhttp_post) | `Task` | HTTP POST. |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT. |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE. |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS. |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH. |
| [wait_all_v](#taskwait_all_v) | `Variant` | Tunggu `all_v` dalam satu panggilan. |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | Tunggu `all_settled_v` dalam satu panggilan. |
| [wait_any_v](#taskwait_any_v) | `Variant` | Tunggu `any_v` dalam satu panggilan. |
| [wait_race_v](#taskwait_race_v) | `Variant` | Tunggu `race_v` dalam satu panggilan. |
| [wait_count_v](#taskwait_count_v) | `Variant` | Tunggu `count_v` dalam satu panggilan. |
| [wait_index_v](#taskwait_index_v) | `Variant` | Tunggu `index_v` dalam satu panggilan. |
| [wait_delay](#taskwait_delay) | `Variant` | Tunggu `delay` dalam satu panggilan. |
| [wait_defer](#taskwait_defer) | `Variant` | Tunggu `defer` dalam satu panggilan. |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | Tunggu `defer_idle_frame` dalam satu panggilan. |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | Tunggu `defer_idle` dalam satu panggilan. |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | Tunggu `defer_physics_frame` dalam satu panggilan. |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | Tunggu `defer_physics` dalam satu panggilan. |
| [wait](#taskwait) | `Variant` | Tunggu task ini. |
| [is_pending](#taskis_pending) | `bool` | Uji keadaan menunggu. |
| [is_completed](#taskis_completed) | `bool` | Uji keadaan selesai. |
| [is_canceled](#taskis_canceled) | `bool` | Uji keadaan dibatalkan. |
| [get_state](#taskget_state) | `int` | Baca pemalar keadaan tepat. |
| [get_name](#taskget_name) | `StringName` | Baca nama nyahpepijat. |

<a id="creation"></a>

## Penciptaan

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

Mencipta task yang sudah selesai.

**Kes penggunaan**

* Kembalikan nilai segerak daripada fungsi yang sebaliknya mengembalikan `Task`.
* Mulakan rantaian `then`.
* Sediakan nilai lalai atau sandaran.
* Tulis ujian yang tidak perlu menunggu.

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

Mencipta task yang sudah dibatalkan. `wait()` mengembalikan `null`.

**Kes penggunaan**

* Mewakili pengesahan yang gagal atau operasi yang tidak tersedia.
* Pintaskan rantaian.
* Uji laluan pembatalan.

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

Mencipta task yang tidak pernah selesai dengan sendirinya.

**Kes penggunaan**

* Kekalkan cabang dalam keadaan menunggu sehingga sumber lain membatalkannya.
* Uji tingkah laku tamat masa dan pembatalan.
* Pegang slot pemegang tempat dalam komposisi.

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

Mengembalikan `[task, complete: Callable, cancel: Callable]`.

**Kes penggunaan**

* Balut API yang melaporkan penyelesaian melalui callback.
* Benarkan alat editor melengkapkan task secara manual.
* Bina jambatan peristiwa tersuai tanpa kelas.

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

Panggil tepat satu daripada `complete` / `cancel`, sekali sahaja.

<a id="methods-and-callables"></a>

## Kaedah dan callable

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

Memanggil kaedah bernama dan menggunakan nilai pulangannya sebagai keputusan. Kaedah dengan satu
argumen `Callable` tambahan menerima callable pembatalan task.

**Kes penggunaan**

* Balut coroutine sedia ada seperti `load_level()`.
* Ikut konvensyen biasa kaedah `wait()` (nama lalai).
* Tukar kaedah yang berjalan lama kepada nilai yang boleh dikomposisi.

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

Memanggil `Callable` secara langsung.

**Kes penggunaan**

* Gunakan lambda sebaris.
* Balut callable yang disimpan dalam pemboleh ubah.
* Elakkan menyimpan rujukan objek apabila callable sudah membawanya.

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Memanggil kaedah bernama dengan argumen yang ditambahkan di hadapan.

**Kes penggunaan**

* Guna semula kaedah berparameter.
* Aplikasi separa (`load("a")`, `load("b")`).
* Pastikan tapak panggilan ringkas dalam komposisi.

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Varian bukan vararg untuk array argumen. Gunakannya apabila argumen dibina
secara dinamik.

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Memanggil callable dengan argumen yang ditambahkan di hadapan.

**Kes penggunaan**

* Ikat penerima dan argumen pada lambda.
* Tukar callable umum kepada operasi tanpa argumen.

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Varian bukan vararg untuk array argumen.

<a id="signals"></a>

## Isyarat

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

Menunggu pancaran seterusnya bagi isyarat bernama. Keputusannya ialah `Array` bagi
argumen isyarat.

**Kes penggunaan**

* Tunggu pemberitahuan sekali sahaja.
* Tunggu isyarat penyelesaian UI/animasi/audio.
* Ikut konvensyen isyarat `completed` (nama lalai).

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

Menunggu nilai `Signal`.

**Kes penggunaan**

* Pemanggil sudah mempunyai objek isyarat.
* Hantar isyarat melalui API generik.

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

Menunggu pancaran isyarat yang argumennya sepadan dengan penapis.

**Kes penggunaan**

* Tunggu id entiti tertentu.
* Tunggu peralihan keadaan tertentu.
* Abaikan pancaran yang tidak berkaitan.

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

Varian bukan vararg untuk array penapis.

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

Varian ditapis yang mengambil nilai `Signal`.

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

Varian bukan vararg untuk array penapis.

<a id="normalization"></a>

## Penormalan

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

Menormalkan nilai INIT dinamik kepada task. Lihat
[jadual INIT](concepts.md#init-normalization).

**Kes penggunaan**

* Bina API generik yang menerima nilai, callable, isyarat atau task.
* Nyahserialisasi konfigurasi kepada sumber task.
* Sokong penerangan task yang disediakan pemalam.

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

Varian bukan vararg bagi `from`.

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## Kesinambungan

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

Menjalankan kaedah bernama selepas task ini selesai.

**Kes penggunaan**

* Saluran berjujukan: muat → hurai → guna.
* Proses hasil selepas itu tanpa await bersarang.
* Kekalkan setiap langkah sebagai kaedah bernama.

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

Jika task ini dibatalkan, kesinambungan tidak dipanggil dan task yang dikembalikan
dibatalkan.

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

Menjalankan callable selepas task ini selesai.

**Kes penggunaan**

* Transformasi sebaris.
* Tukar keputusan kepada bentuk lain.
* Mulakan coroutine yang memerlukan keputusan sebelumnya.

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

Menjalankan kaedah bernama dengan argumen yang ditambahkan di hadapan selepas selesai.

**Kes penggunaan**

* Guna semula kaedah pemprosesan selepas berparameter.
* Hantar konfigurasi ke langkah seterusnya.

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

Varian bukan vararg untuk array argumen.

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

Menjalankan callable dengan argumen yang ditambahkan di hadapan selepas selesai.

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

Varian bukan vararg untuk array argumen.

### Task.then

```gdscript
func then(...init: Array) -> Task
```

Menormalkan kesinambungan dinamik. Ia menerima nilai, task, objek dengan
kaedah `wait()`, callable atau penerangan komposit.

**Kes penggunaan**

* Bina saluran daripada data.
* Teruskan dengan nilai biasa apabila tiada kerja diperlukan.
* Hantar ke varian `then_*` yang sesuai.

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

Varian bukan vararg bagi `then`.

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## Kombinator

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

Menunggu semua input selesai. Keputusan: `Array` keputusan mengikut susunan input.
Dibatalkan apabila mana-mana input dibatalkan. Input kosong selesai dengan `[]`.

**Kes penggunaan**

* Jalankan kerja bebas secara selari.
* Muatkan beberapa sumber sebelum memasuki adegan.
* Kumpul keputusan daripada berbilang perkhidmatan.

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

Varian bukan vararg bagi `all`.

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

Menunggu semua input mencapai keadaan akhir, sama ada selesai atau dibatalkan. Keputusan: `Array`
objek `Task`. Tidak pernah membatalkan kerana input.

**Kes penggunaan**

* Jalankan semua langkah pembersihan atau pengesahan walaupun ada yang gagal.
* Laporkan kejayaan/kegagalan setiap item.
* Periksa kegagalan tanpa membatalkan kelompok.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

Varian bukan vararg bagi `all_settled`.

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

Selesai dengan keputusan input pertama yang **selesai**. Dibatalkan apabila semua input
dibatalkan. Input kosong dibatalkan.

**Kes penggunaan**

* Ambil respons berjaya terpantas.
* Cuba beberapa pelayan cermin atau cache.
* Tunggu salah satu daripada beberapa isyarat alternatif.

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

Varian bukan vararg bagi `any`.

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

Selesai apabila input pertama **mencapai keadaan akhir**, walaupun input itu dibatalkan.
Keputusannya ialah input yang mencapai keadaan akhir sebagai `Task`. Input kosong kekal menunggu
selama-lamanya.

**Kes penggunaan**

* Kesan operasi mana yang selesai dahulu, termasuk kegagalan.
* Laksanakan corak selesai-dahulu yang mana kegagalan juga merupakan maklumat.
* Gabungkan dengan `Cancel.timeout` apabila race kosong yang menunggu mesti dihadkan.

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

Varian bukan vararg bagi `race`.

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

Menunggu semua input mencapai keadaan akhir dan mengembalikan bilangan input yang selesai.

**Kes penggunaan**

* Laporkan berapa banyak daripada N operasi yang berjaya.
* Nilai kejayaan separa.
* Himpunkan keputusan kelompok tanpa menyimpan setiap task.

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

Varian bukan vararg bagi `count`.

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

Selesai dengan indeks berasaskan sifar bagi input pertama yang selesai. Dibatalkan jika semua
input dibatalkan. Input kosong dibatalkan.

**Kes penggunaan**

* Ketahui alternatif mana yang berjaya.
* Pilih sumber atau endpoint yang sepadan mengikut kedudukan.
* Diagnosis isyarat mana yang dicetuskan dahulu.

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

Varian bukan vararg bagi `index`.

<a id="timing"></a>

## Pemasaan

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

Menunggu `timeout` saat. Keputusannya ialah `timeout`. Tamat masa negatif membatalkan;
sifar selesai serta-merta dengan `0.0`.

**Kes penggunaan**

* Pemasaan: cooldown, kelewatan animasi, backoff cubaan semula.
* Sediakan sandaran selepas tamat masa dengan `Task.any`.
* Batalkan task yang ditunggu itu sendiri dengan `Cancel.timeout`.
* Tangguh sebelum meneruskan saluran.

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

Selesai pada penghujung baris gilir panggilan tertunda semasa. Keputusan: `null`.

**Kes penggunaan**

* Biarkan isyarat/callback semasa selesai sebelum meneruskan.
* Elakkan memasuki semula bekas semasa ia sedang diubah suai.
* Pecahkan gelung segerak yang panjang kepada beberapa giliran.

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

Selesai pada permulaan bingkai melahu seterusnya. Keputusan: delta proses.

**Kes penggunaan**

* Tunggu satu bingkai yang dirender.
* Segerakkan dengan visual yang dipacu `_process`.
* Pengukuran pemasaan dalam ujian.

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

Selesai pada penghujung bingkai melahu seterusnya. Keputusan: delta proses.

**Kes penggunaan**

* Tunggu sehingga semua pemprosesan melahu untuk bingkai itu telah dijalankan.
* Tangguh kerja sehingga kemas kini susun atur/animasi selesai.

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

Selesai pada permulaan bingkai fizik seterusnya. Keputusan: delta fizik.

**Kes penggunaan**

* Segerakkan dengan pemprosesan fizik.
* Ukur pemasaan bingkai fizik.

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

Selesai pada penghujung bingkai fizik seterusnya. Keputusan: delta fizik.

**Kes penggunaan**

* Tunggu resolusi fizik sebelum meneruskan.
* Tangguh perubahan sehingga selepas callback fizik.

<a id="results"></a>

## Keputusan

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

Membuka balutan keputusan `Awaitable` bersarang. `0` membalut task semasa tanpa
membuka balutan; kedalaman negatif membatalkan.

**Kes penggunaan**

* Kaedah mengembalikan `Task` dan pemanggil mahukan nilainya.
* Ratak komposisi bersarang.
* Normalkan API heterogen.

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

Memuatkan sumber pada thread pekerja. Selesai dengan sumber atau dibatalkan apabila
ralat.

**Kes penggunaan**

* Muatkan adegan/sumber tanpa menyekat thread utama.
* Muatkan beberapa sumber secara selari dengan `all`.
* Pramuat aset sebelum peralihan.

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

Kilang HTTP berkongsi format keputusan yang sama:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Tamat masa negatif membatalkan; `0` bermaksud tiada tamat masa. Kod status ralat seperti
`404` masih selesai dengan respons; hanya kegagalan permintaan dan tamat masa membatalkan.

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**Kes penggunaan:** ambil data JSON/API, tinjau endpoint, muat turun fail.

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

**Kes penggunaan:** semak sama ada sumber wujud, baca header tanpa memuat turun
body.

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Kes penggunaan:** hantar borang, cipta sumber, hantar JSON (`body` sebagai string).

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Kes penggunaan:** ganti sumber, muat naik dokumen penuh.

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Kes penggunaan:** buang sumber, hantar body dengan permintaan pemadaman.

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Kes penggunaan:** temui kaedah yang dibenarkan (preflight gaya CORS), periksa keupayaan API.

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**Kes penggunaan:** kemas kini sumber sebahagian, hantar dokumen perubahan minimum.

<a id="wait-helpers"></a>

## Pembantu tunggu

Pembantu ini mencipta task dan menunggunya dalam satu panggilan. Setiap satu menerima
argumen terakhir `cancel: Cancel` pilihan. Gunakannya apabila anda tidak perlu memeriksa task
selepas itu; cipta task secara eksplisit apabila anda memerlukan `is_completed()` /
`is_canceled()`.

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Menunggu `all_v`. Mengembalikan array keputusan atau `null` jika dibatalkan.

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Menunggu `all_settled_v`. Mengembalikan array task atau `null` jika dibatalkan.

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Menunggu `any_v`. Mengembalikan keputusan pertama yang selesai atau `null` jika dibatalkan.

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Menunggu `race_v`. Mengembalikan task pertama yang mencapai keadaan akhir atau `null` jika tunggu luar
dibatalkan.

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Menunggu `count_v`. Mengembalikan kiraan selesai atau `null` jika dibatalkan.

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

Menunggu `index_v`. Mengembalikan indeks pertama yang selesai atau `null` jika dibatalkan.

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

Menunggu `delay`. Mengembalikan nilai kelewatan atau `null` jika dibatalkan.

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

Menunggu `defer`. Mengembalikan `null` sama ada ia selesai atau dibatalkan; gunakan
`Task.defer()` secara langsung jika anda perlu membezakannya.

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

Menunggu `defer_idle_frame`. Mengembalikan delta proses atau `null` jika dibatalkan.

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

Menunggu `defer_idle`. Mengembalikan delta proses atau `null` jika dibatalkan.

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

Menunggu `defer_physics_frame`. Mengembalikan delta fizik atau `null` jika dibatalkan.

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

Menunggu `defer_physics`. Mengembalikan delta fizik atau `null` jika dibatalkan.

<a id="inspection"></a>

## Pemeriksaan

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Menunggu sehingga task mencapai keadaan akhir. Mengembalikan keputusan atau `null` jika dibatalkan.

**Kes penggunaan**

* Baca keputusan isyarat/kaedah.
* Sertai komposisi.
* Gunakan tamat masa atau pembatalan luaran.

Mesti digunakan dengan `await`. Jika task sudah mencapai keadaan akhir, ia kembali
serta-merta.

### Task.is_pending

```gdscript
func is_pending() -> bool
```

`true` selagi tidak selesai dan tidak dibatalkan.

**Kes penggunaan**

* Elakkan memulakan kerja pendua.
* Tentukan sama ada task masih memerlukan sumber pembatalan.
* Tegaskan keadaan awal dalam ujian.

### Task.is_completed

```gdscript
func is_completed() -> bool
```

`true` apabila keputusan tersedia.

**Kes penggunaan**

* Bezakan keputusan `null` yang selesai daripada pembatalan.
* Semak task selepas diaktifkan semula.
* Sahkan keputusan kelompok.

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

`true` apabila task dibatalkan.

**Kes penggunaan**

* Laporkan tamat masa/kegagalan.
* Cabangkan logik pembersihan.
* Tegaskan pembatalan dalam ujian.

### Task.get_state

```gdscript
func get_state() -> int
```

Mengembalikan salah satu pemalar `Task.STATE_*`.

**Kes penggunaan**

* Pengelogan dan diagnostik.
* Bezakan kedua-dua keadaan menunggu.
* Kod protokol yang menserialkan keadaan.

### Task.get_name

```gdscript
func get_name() -> StringName
```

Mengembalikan nama nyahpepijat seperti `&"Task.delay"`. Nama itu tidak unik.

**Kes penggunaan**

* Mesej log.
* Label penyahpepijat.
* Penegasan ujian.
