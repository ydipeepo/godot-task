[Kembali ke indeks dokumentasi](index.md)

<a id="concepts"></a>

# Konsep

Halaman ini menerangkan model di sebalik API. Untuk butiran setiap kaedah, lihat
[Rujukan Task](reference-task.md) dan [Rujukan Cancel](reference-cancel.md).

## Awaitable

`Awaitable` ialah antara muka minimum:

```gdscript
@abstract func wait(cancel: Cancel = null) -> Variant
```

`wait()` mesti dipanggil dengan `await`. Ia mengembalikan:

* hasil apabila operasi **selesai**;
* `null` apabila operasi **dibatalkan**.

`Task` ialah pelaksanaan utama. Jangan laksanakan `Awaitable` secara langsung; terbitkan
daripada [CustomTask](reference-custom.md) sebaliknya.

<a id="task-lifecycle"></a>

## Kitaran hayat Task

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

`Task` sentiasa berada dalam tepat satu keadaan:

| Pemalar | Nilai | Maksud | Terminal |
| --- | --- | --- | --- |
| `Task.STATE_PENDING` | 0 | Belum ada hasil, tiada pemanggil menunggu. | Tidak |
| `Task.STATE_PENDING_WITH_WAITERS` | 1 | Belum ada hasil, sekurang-kurangnya satu pemanggil berada dalam `wait()`. | Tidak |
| `Task.STATE_COMPLETED` | 2 | Hasil tersedia. | Ya |
| `Task.STATE_CANCELED` | 3 | Tiada hasil. | Ya |

```text
STATE_PENDING
  -> STATE_PENDING_WITH_WAITERS   (a caller starts waiting)
  -> STATE_COMPLETED              (terminal)
  -> STATE_CANCELED               (terminal)
```

Setelah selesai atau dibatalkan, task tidak akan berubah lagi. Selepas
`await task.wait(...)`, task sentiasa sama ada selesai atau dibatalkan.

<a id="reading-the-result"></a>

### Membaca hasil

```gdscript
var task := Task.delay(0.5)
var result: Variant = await task.wait()

if task.is_completed():
	print(result) # 0.5
elif task.is_canceled():
	print("canceled")
```

Task yang selesai boleh mengembalikan `null` secara sah. Apabila `null` ialah hasil yang sah,
sentiasa semak `is_completed()` / `is_canceled()` selepas menunggu. Perkara yang sama terpakai
pada `all_settled()`, yang mengembalikan array objek `Task` dan bukan nilai mentah.

<a id="inspection"></a>

### Pemeriksaan

```gdscript
task.is_pending()
task.is_completed()
task.is_canceled()
task.get_state()  # one of Task.STATE_*
task.get_name()   # debug name such as &"Task.delay"; not unique
```

Gunakan `is_pending()` dan bukan membandingkan dengan kedua-dua pemalar pending secara manual.

<a id="cancellation"></a>

## Pembatalan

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

`Cancel` ialah permintaan sehala:

```text
pending -> requested (terminal)
```

Ia bersifat kerjasama. Task memerhati cancel yang dihantar kepada `wait()`:

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Apabila cancel meminta pembatalan semasa task menunggu:

1. `wait()` mengembalikan `null`.
2. Keadaan task menjadi `STATE_CANCELED`.
3. Sebarang sumber yang dimiliki oleh task dimuktamadkan.

Jika task sudah selesai, menghantar cancel yang sudah diminta tidak membuang hasil;
`wait()` mengembalikan hasil tersimpan dengan segera.

<a id="cancellation-is-part-of-the-task-not-only-the-wait"></a>

### Pembatalan ialah sebahagian daripada task, bukan hanya wait

Membatalkan wait membatalkan task. Ini disengajakan: `Task` yang dibatalkan ialah nilai
yang dimuktamadkan yang boleh diperhatikan oleh task lain. Ia juga bermakna task tidak
sepatutnya digunakan semula selepas wait-nya dibatalkan.

<a id="combining-cancellation-sources"></a>

### Menggabungkan sumber pembatalan

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(5.0),
	Cancel.from_signal_name(self, &"canceled"),
	Cancel.deferred())
```

`Cancel.merged()` kosong sudah pun diminta. `Cancel.merged(a, b)` diminta sebaik sahaja
mana-mana input diminta.

<a id="propagating-cancellation-through-a-chain"></a>

### Menyebarkan pembatalan melalui rantaian

Apabila task menunggu task lain dan patut menghentikan anak apabila induk dimuktamadkan,
gunakan `CustomTask.get_cascade_cancel()`:

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Cancel yang dikembalikan diminta apabila induk selesai **atau** dibatalkan. Ini
menghalang wait anak terbiar apabila hanya satu cabang komposisi diperlukan.

Untuk task tersuai yang menunggu `CustomTask` lain, gunakan
`temporary_wait(self)` / `temporary_release(self)` dan bukan `wait()`. Lihat
[Task tersuai dan pembatalan](reference-custom.md).

<a id="task-sources"></a>

## Sumber Task

<a id="completed-canceled-and-never"></a>

### Selesai, dibatalkan dan tidak pernah selesai

| Factory | Keadaan | Hasil |
| --- | --- | --- |
| `Task.completed(value)` | Selesai | `value` |
| `Task.canceled()` | Dibatalkan | `null` |
| `Task.never()` | Menunggu | Tidak pernah selesai tanpa `Cancel` |
| `Task.with_operators()` | Menunggu | Dimuktamadkan oleh callable yang dikembalikan |

`Task.with_operators()` mengembalikan `[task, complete, cancel]`. Panggil tepat satu daripada
`complete` atau `cancel`, dan panggil sekali sahaja.

<a id="methods-and-coroutines"></a>

### Kaedah dan korutin

`Task.from_method` / `from_method_name` memanggil kaedah itu dan menggunakan nilai pulangannya
sebagai hasil. Sesuatu kaedah boleh menjadi korutin (gunakan `await` di dalamnya).

Jika kaedah menerima satu `Callable` tambahan sebagai argumen terakhirnya, task menghantar
callable pembatalannya:

```gdscript
func work(cancel: Callable) -> String:
	await get_tree().create_timer(10.0).timeout
	if cancel.is_valid():
		cancel.call()
	return "finished"

var task := Task.from_method_name(self, &"work")
var result: Variant = await task.wait(Cancel.timeout(1.0))
```

Varian terikat mendahulukan argumen yang dibekalkan:

```gdscript
func add(a: int, b: int) -> int:
	return a + b

var task := Task.from_bound_method_name(self, &"add", 2, 3)
```

<a id="signals"></a>

### Isyarat

Task yang disokong isyarat selesai pada pancaran seterusnya. Hasilnya ialah `Array` argumen
isyarat:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_signal_name(self, &"changed")
changed.emit("items", 3)
var result: Variant = await task.wait()
assert(result == ["items", 3])
```

Varian ditapis menunggu pancaran yang sepadan:

```gdscript
signal changed(name: String, count: int)

var task := Task.from_filtered_signal_name(self, &"changed", "items", Task.SKIP)
```

* Saiz penapis mesti sepadan dengan bilangan argumen isyarat.
* `Task.SKIP` / `Cancel.SKIP` sepadan dengan mana-mana nilai untuk argumen itu.
* Tanpa penapis, pancaran pertama menang.

<a id="delay-and-frame-boundaries"></a>

### Kelewatan dan sempadan bingkai

| Factory | Selesai pada | Hasil |
| --- | --- | --- |
| `Task.delay(t)` | Selepas `t` saat | `t` |
| `Task.defer()` | Penghujung baris gilir tertunda semasa | `null` |
| `Task.defer_idle_frame()` | Permulaan bingkai melahu seterusnya | delta proses |
| `Task.defer_idle()` | Penghujung bingkai melahu seterusnya | delta proses |
| `Task.defer_physics_frame()` | Permulaan bingkai fizik seterusnya | delta fizik |
| `Task.defer_physics()` | Penghujung bingkai fizik seterusnya | delta fizik |

`Task.delay` dengan timeout negatif mengembalikan task yang dibatalkan; sifar selesai
serta-merta dengan `0.0`. `ignore_pause` dan `ignore_time_scale` diteruskan kepada
`SceneTreeTimer` asas.

<a id="resource-loads-and-http"></a>

### Pemuatan sumber dan HTTP

`Task.load` menggunakan utas pekerja dan selesai dengan sumber yang dimuatkan.
`Task.http_*` menggunakan `HTTPRequest` dan selesai dengan kamus hasil:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

Kedua-duanya membatalkan apabila gagal. Kod status ralat HTTP seperti `404` tetap selesai
dengan badan respons; hanya kegagalan permintaan dan timeout yang membatalkan task.

<a id="composition-semantics"></a>

## Semantik komposisi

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

Selesai apabila **semua** input selesai. Hasilnya ialah `Array` mengikut susunan input.
Dibatalkan apabila mana-mana input dibatalkan. Input kosong selesai dengan `[]`.

```gdscript
var result: Variant = await Task.wait_all_v([a, b, c])
```

### all_settled

Selesai apabila **semua** input dimuktamadkan, sama ada selesai atau dibatalkan. Hasilnya
ialah `Array` objek `Task`. Input kosong selesai dengan `[]`.

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
if tasks[1].is_completed():
	print(await tasks[1].wait())
```

### any

Selesai dengan hasil input **pertama yang selesai**. Dibatalkan apabila semua input
dibatalkan. Input kosong dibatalkan serta-merta.

```gdscript
var first: Variant = await Task.wait_any_v([slow, fast])
```

### race

Selesai apabila **mana-mana** input dimuktamadkan, termasuk input yang dibatalkan. Hasilnya
ialah input yang dimuktamadkan sebagai `Task`, bukan nilai mentahnya. Input kosong kekal
menunggu selama-lamanya.

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
```

Perbezaan daripada `any`: `any` menunggu nilai **selesai** dan mengabaikan input yang
dibatalkan sehingga semua dibatalkan; `race` menerima input **pertama yang dimuktamadkan**,
walaupun yang dibatalkan.

<a id="count-and-index"></a>

### count dan index

`count` selesai dengan bilangan input yang selesai selepas semua input dimuktamadkan.
`index` selesai dengan indeks berasaskan sifar bagi input pertama yang selesai dan
dibatalkan jika semua input dibatalkan.

```gdscript
var completed_count: Variant = await Task.wait_count_v([a, b, c])
var first_index: Variant = await Task.wait_index_v([a, b, c])
```

<a id="empty-input-summary"></a>

### Ringkasan input kosong

| Factory | Tingkah laku input kosong |
| --- | --- |
| `all` | selesai dengan `[]` |
| `all_settled` | selesai dengan `[]` |
| `any` | dibatalkan |
| `race` | menunggu selama-lamanya |
| `count` | selesai dengan `0` |
| `index` | dibatalkan |
| `Cancel.merged` | diminta serta-merta |

<a id="init-normalization"></a>

## Normalisasi INIT

`Task.from(...)` menormalkan argumennya dengan keutamaan ini. Baris yang lebih bawah
mempunyai keutamaan yang lebih rendah.

| INIT | Penghantaran |
| --- | --- |
| `Object, String, Array` | `from_bound_method_name` jika kaedah wujud, jika tidak `from_filtered_signal_name` jika isyarat wujud |
| `Object, String` | `from_method_name` jika kaedah wujud, jika tidak `from_signal_name` jika isyarat wujud |
| `Callable, Array` | `from_bound_method` |
| `Signal, Array` | `from_filtered_signal` |
| `Task` / `Awaitable` | membalut task; task yang telah dibatalkan kekal dibatalkan |
| `Object` | `from_method_name(object, &"wait")` jika ia mempunyai `wait()`, jika tidak `from_signal_name(object, &"completed")` |
| `Callable` | `from_method` |
| `Signal` | `from_signal` |
| Nilai biasa | `completed(value)` |

`Task.then(...)` menggunakan idea yang sama tetapi menghantar kepada kaedah `then_*` yang
sepadan.

`Cancel.from(...)` mempunyai normalisasi tersendiri:

| INIT | Penghantaran |
| --- | --- |
| `Object, String, Array` | `from_filtered_signal_name` |
| `Object, String` | `from_signal_name` |
| `Signal, Array` | `from_filtered_signal` |
| `Signal` | `from_signal` |
| `Cancel` | membalutnya; cancel yang telah diminta kekal diminta |
| `Object` | `from_signal_name(object, &"completed")` |
| Kosong | `canceled()` |
| Lain-lain | cancel yang diminta (dan mesej ralat) |

<a id="monitoring-and-deadlocks"></a>

## Pemantauan dan deadlock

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

Task tersuai dan cancel yang boleh menunggu selama-lamanya patut mewarisi
`MonitoredCustomTask` / `MonitoredCustomCancel` dan melaksanakan
`is_indefinitely_pending()`.

Add-on menyemak objek dipantau yang menunggu sekali setiap bingkai. Deadlock hanya
disahkan selepas `is_indefinitely_pending()` mengembalikan `true` pada
`godot_task/monitor/confirm_frames` semakan berturut-turut (lalai `2`). Apabila disahkan:

* task yang dipantau dibatalkan melalui `release_cancel()`;
* cancel yang dipantau diminta melalui `request()`.

Selepas pengesanan, pemantau boleh menjalankan sehingga
`godot_task/monitor/max_recursion` rondaan susulan dalam bingkai yang sama untuk
memuktamadkan task yang bergantung pada task yang deadlock.

Pemantauan dikawal oleh tetapan projek `godot_task/monitor/*`. Ia ialah jaring keselamatan
untuk pepijat, bukan mekanisme aliran kawalan biasa.

<a id="errors-and-debug-settings"></a>

## Ralat dan tetapan nyahpepijat

Kaedah factory mengesahkan inputnya. Apabila ralat, ia mencetak mesej add-on
(melainkan `godot_task/debug/suppress_error_message` didayakan) dan mengembalikan
task/cancel yang dibatalkan dan bukannya melontar.

Pengesahan kaedah dan isyarat yang ketat boleh menolak tandatangan lebih awal:

* `godot_task/debug/enable_strict_method_validation`
* `godot_task/debug/enable_strict_signal_validation`

<a id="internal-classes"></a>

## Kelas dalaman

Kelas dan fail yang namanya bermula dengan garis bawah (contohnya
`_Autoload.gd`, `_Completed.gd`, `_From*.gd`) ialah butiran pelaksanaan.
Gunakan factory awam dan asas sambungan sebaliknya.
