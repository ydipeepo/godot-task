[Kembali ke indeks dokumentasi](index.md)

<a id="custom-tasks-and-cancels"></a>

# Tugasan dan pembatalan tersuai

Kilang terbina dalam merangkumi kebanyakan kes. Apabila peristiwa atau sumber
luaran memerlukan jenisnya sendiri, terbitkan daripada kelas ini.

| Asas | Gunakan apabila |
| --- | --- |
| `CustomTask` | Anda memerlukan pelaksanaan `Task` tersuai. |
| `CustomCancel` | Anda memerlukan sumber pembatalan tersuai. |
| `MonitoredCustomTask` | Tugasan tersuai boleh mengalami kebuntuan dan patut dikesan. |
| `MonitoredCustomCancel` | Pembatalan tersuai boleh tersangkut dan patut dikesan. |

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

`CustomTask` melaksanakan pengurusan rekod `Task`. Anda menyediakan:

* nama nyahpepijat yang dihantar kepada pembina;
* peristiwa yang memanggil `release_complete(result)` atau `release_cancel()`;
* pembersihan `finalize()`.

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

### Peraturan

* Panggil `release_complete` atau `release_cancel` **tepat sekali**.
* `finalize()` dipanggil tepat sekali selepas tugasan selesai. Jangan panggilnya
  sendiri.
* Putuskan sambungan isyarat dan lepaskan sumber dalam `finalize()`.
* `CustomTask` bermula dalam keadaan menunggu. Ia tidak selesai sehingga anda
  melepaskannya.
* Jika anda menunggu `CustomTask` lain, gunakan `temporary_wait` / `temporary_release`.
* Jika anda menunggu `Task` biasa, hantar `get_cascade_cancel()` sebagai pembatalan.

### CustomTask.get_name

```gdscript
func get_name() -> StringName
```

Memulangkan nama yang dihantar kepada `super(name)`. Melaksanakan `Task.get_name`.

**Kes penggunaan:** log, label nyahpepijat, penegasan ujian.

### CustomTask.get_state

```gdscript
func get_state() -> int
```

Memulangkan keadaan yang dikekalkan oleh `CustomTask`.

**Kes penggunaan:** diagnostik dan pembalakan yang memerlukan keadaan tepat.

### CustomTask.get_cascade_cancel

```gdscript
func get_cascade_cancel() -> Cancel
```

Memulangkan pembatalan kongsi yang diminta apabila tugasan ini selesai, sama ada
melalui penyempurnaan atau pembatalan.
Jika tugas sudah selesai, pembatalan yang dipulangkan sudah diminta.

**Kes penggunaan**

* Hantarkannya kepada `Task.wait(cancel)` anak supaya anak berhenti apabila induk
  selesai.
* Elakkan tunggu yatim dalam penggabung dan tugasan tersuai.
* Hentikan kerja latar apabila hanya hasil induk masih diperlukan.

```gdscript
var result: Variant = await child.wait(get_cascade_cancel())
```

Jangan minta pembatalan yang dipulangkan secara manual.

### CustomTask.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

Menunggu sehingga `release_complete` atau `release_cancel` dipanggil. Permintaan
pembatalan membatalkan tugasan ini melalui `release_cancel`.

**Kes penggunaan:** pemanggil menunggu tugasan tersuai sama seperti tugasan
terbina dalam.

### CustomTask.release_complete

```gdscript
func release_complete(result: Variant = null) -> void
```

Menyimpan hasil, beralih kepada selesai, dan membangunkan penunggu.

**Kes penggunaan**

* Selesaikan apabila operasi luaran berjaya.
* Terbitkan nilai akhir saluran paip manual.
* Pulangkan nilai daripada jambatan peristiwa tersuai.

```gdscript
func _on_finished(value: Variant) -> void:
	release_complete(value)
```

### CustomTask.release_cancel

```gdscript
func release_cancel() -> void
```

Beralih kepada dibatalkan dan membangunkan penunggu. `wait()` memulangkan `null`.

**Kes penggunaan**

* Gagalkan operasi luaran.
* Batalkan apabila objek yang diperlukan hilang.
* Laksanakan tamat masa tersuai atau kegagalan pengesahan.

```gdscript
func _on_failed() -> void:
	release_cancel()
```

### CustomTask.temporary_wait

```gdscript
func temporary_wait(object: Object) -> Variant
```

Menunggu `CustomTask` lain tanpa mendaftarkan pembatalan pemanggil padanya.
Hantar `self` sebagai `object`.

**Kes penggunaan**

* Susun tugasan tersuai tanpa mengganggu penunggu tugasan dalaman.
* Tunggu tugasan kongsi daripada berbilang tugasan tersuai.
* Lepaskan penunggu tertentu dengan `temporary_release`.

```gdscript
var result: Variant = await other_task.temporary_wait(self)
```

Setiap panggilan mesti dipasangkan dengan `temporary_release`, biasanya dalam
`finalize()`.

### CustomTask.temporary_release

```gdscript
func temporary_release(object: Object) -> void
```

Melepaskan tunggu yang dicipta oleh `temporary_wait(object)`. Pelepasan yang
berlaku sebelum `temporary_wait` diingati, jadi tunggu itu memulangkan
serta-merta.

**Kes penggunaan**

* Batalkan kebergantungan tanpa membatalkan tugasan dalaman.
* Bersihkan dalam `finalize()`.
* Biarkan tugasan selesai semasa tanggungannya sedang dibuang.

```gdscript
func finalize() -> void:
	other_task.temporary_release(self)
```

### CustomTask.finalize

```gdscript
func finalize() -> void
```

Cangkuk pembersihan dipanggil tepat sekali apabila tugasan selesai.

**Kes penggunaan**

* Putuskan sambungan isyarat.
* Bebaskan nod/pemasa pekerja.
* Lepaskan rujukan `temporary_wait`.

Jangan panggilnya secara langsung.

<a id="complete-example-signal-backed-custom-task"></a>

### Contoh lengkap: tugasan tersuai disokong isyarat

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

### Contoh lengkap: menyusun tugasan tersuai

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

`CustomCancel` melaksanakan pengurusan rekod `Cancel`. Anda menyediakan:

* nama nyahpepijat yang dihantar kepada pembina;
* peristiwa yang memanggil `request()`;
* pembersihan `finalize()`.

```gdscript
class MyCancel extends CustomCancel:

	func _init() -> void:
		super(&"MyCancel")
		# Connect the external event here and call request().

	func finalize() -> void:
		pass
```

<a id="rules"></a>

### Peraturan

* Panggil `request()` apabila peristiwa berlaku. Panggilan kemudian diabaikan.
* `requested` dipancarkan sekali.
* `finalize()` dipanggil tepat sekali selepas permintaan. Jangan panggilnya
  sendiri.
* Putuskan sambungan isyarat dan lepaskan sumber dalam `finalize()`.

### CustomCancel.is_requested

```gdscript
func is_requested() -> bool
```

Memulangkan sama ada pembatalan telah diminta.

**Kes penggunaan:** elakkan memulakan kerja baharu selepas pembatalan, tegaskan
keadaan dalam ujian, lindungi pembersihan.

### CustomCancel.get_name

```gdscript
func get_name() -> StringName
```

Memulangkan nama yang dihantar kepada `super(name)`.

**Kes penggunaan:** log, label nyahpepijat, penegasan ujian.

### CustomCancel.request

```gdscript
func request() -> void
```

Meminta pembatalan, memancarkan `requested`, dan memanggil `finalize()` sekali.

**Kes penggunaan**

* Butang atau tindakan input meminta pembatalan.
* Objek jangka hayat dibebaskan.
* Protokol tersuai menerima mesej pembatalan.

```gdscript
func _on_cancel_pressed() -> void:
	request()
```

### CustomCancel.finalize

```gdscript
func finalize() -> void
```

Cangkuk pembersihan dipanggil tepat sekali selepas permintaan.

**Kes penggunaan**

* Putuskan sambungan isyarat sumber.
* Bebaskan pemasa atau pekerja.
* Kosongkan rujukan.

Jangan panggilnya secara langsung.

<a id="complete-example-custom-cancel-from-a-method"></a>

### Contoh lengkap: pembatalan tersuai daripada kaedah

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

`MonitoredCustomTask` ialah `CustomTask` yang melaporkan kebuntuan kepada pemantau
tambahan. Gunakannya apabila pepijat boleh menyebabkan tugasan menunggu
selama-lamanya.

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

Dipanggil secara berkala semasa tugasan menunggu. Pulangkan `true` hanya apabila
tiada peristiwa masa depan boleh menyelesaikannya. Pemantau memanggil
`release_cancel()` selepas `is_indefinitely_pending()` memulangkan `true` pada
`godot_task/monitor/confirm_frames` pemeriksaan berturut-turut (lalai `2`).

**Kes penggunaan**

* Kesan pemilik isyarat yang telah dibebaskan.
* Kesan pekerja/sambungan yang hilang.
* Kesan keadaan mustahil dalam mesin keadaan.

Jangan gunakannya sebagai logik tamat masa biasa; gunakan `Cancel.timeout` untuk itu.

## MonitoredCustomCancel

`MonitoredCustomCancel` ialah `CustomCancel` yang melaporkan kebuntuan. Pulangkan
`true` daripada `is_indefinitely_pending()` apabila sumber pembatalan tidak lagi
boleh dicetuskan. Pemantau memanggil `request()` selepas bilangan hasil `true`
berturut-turut yang dikonfigurasikan (`godot_task/monitor/confirm_frames`, lalai
`2`).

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

## Senarai semak untuk pelaksanaan tersuai

1. Panggil `super(name)` dalam `_init`.
2. Selesaikan atau batalkan tepat sekali.
3. Laksanakan `finalize()`.
4. Putuskan sambungan isyarat yang anda sambungkan.
5. Gunakan `get_cascade_cancel()` untuk anak `Task` biasa.
6. Gunakan `temporary_wait` / `temporary_release` untuk anak `CustomTask`.
7. Terbitkan daripada varian dipantau jika menunggu selama-lamanya mungkin berlaku, dan kekalkan
   `is_indefinitely_pending()` benar untuk pemeriksaan berturut-turut.
8. Tambah ujian untuk laluan selesai, batal dan pembersihan.
