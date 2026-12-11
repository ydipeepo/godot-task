[Kembali ke README](../../README.ms.md)

<a id="godot-task-documentation"></a>

# Dokumentasi Godot Task

Godot Task ialah add-on GDScript yang menyediakan satu abstraksi boleh ditunggu untuk
isyarat, korutin, pemasa, pemuatan sumber dan permintaan HTTP. Ia direka untuk kod
pseudo-tak segerak yang mana panggilan balik sebaliknya akan bersarang.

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

## Peta dokumentasi

| Dokumen | Baca apabila anda perlu... |
| --- | --- |
| [Konsep](concepts.md) | Memahami keadaan, pembatalan, nilai INIT dan pemantauan |
| [Rujukan Task](reference-task.md) | Mencari kaedah `Task`, hasilnya dan kes penggunaan |
| [Rujukan Cancel](reference-cancel.md) | Mencari sumber `Cancel` atau idiom pembatalan |
| [Task dan Cancel tersuai](reference-custom.md) | Melaksanakan `Task` atau `Cancel` anda sendiri |
| [Resipi](recipes.md) | Menyalin corak untuk situasi konkrit |

<a id="requirements-and-installation"></a>

## Keperluan dan pemasangan

* Godot **4.8** atau lebih baharu.
* Salin `addons/godot-task` ke dalam projek anda.
* Dayakan **Godot Task** dalam **Project > Project Settings > Plugins**.
* Pemalam menambah singleton `_TaskAutoload` secara automatik.

<a id="what-the-add-on-gives-you"></a>

## Apa yang ditawarkan oleh add-on

* `Task`: nilai yang ditentukan pada masa hadapan dengan keadaan **pending**, **completed** dan
  **canceled**.
* `Cancel`: permintaan pembatalan sehala yang boleh digubah, diberi had masa dan
  ditapis mengikut argumen isyarat.
* `CustomTask` / `CustomCancel`: titik sambungan untuk peristiwa luaran.
* `MonitoredCustomTask` / `MonitoredCustomCancel`: kelas asas task dan
  cancel untuk pelaksanaan tersuai yang melaporkan kebuntuan.
* Penggabung: `all`, `all_settled`, `any`, `race`, `count`, `index`.
* Sumber piawai: kaedah, kaedah terikat, isyarat, isyarat ditapis, kelewatan,
  sempadan bingkai, pemuatan sumber dan permintaan HTTP.

<a id="five-minute-tour"></a>

## Lawatan lima minit

<a id="await-a-value"></a>

### Menunggu nilai

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### Menunggu isyarat

Hasilnya ialah `Array` yang mengandungi argumen isyarat.

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### Menunggu kaedah atau korutin

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### Membatalkan penantian

Menghantar `Cancel` membatalkan penantian **dan** tugasan itu sendiri.

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### Menggabungkan tugasan

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## Tetapan projek

Pemalam mentakrifkan tetapan ini di bawah **Project > Project Settings**:

| Tetapan | Lalai | Tujuan |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | Dayakan pemantauan kebuntuan. |
| `godot_task/monitor/max_recursion` | `3` | Pemeriksaan susulan maksimum selepas kebuntuan dikesan. `0` melumpuhkan pemeriksaan susulan. |
| `godot_task/monitor/confirm_frames` | `2` | Keputusan `true` berturut-turut yang diperlukan sebelum tugasan/pembatalan diselesaikan. |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | Batalkan baki objek dipantau semasa keluar. |
| `godot_task/debug/suppress_error_message` | `false` | Sembunyikan mesej ralat add-on. |
| `godot_task/debug/enable_strict_method_validation` | `false` | Sahkan tandatangan kaedah apabila tugasan dicipta. |
| `godot_task/debug/enable_strict_signal_validation` | `false` | Sahkan penapis isyarat apabila pembatalan/tugasan dicipta. |

<a id="license"></a>

## Lesen

MIT. Lihat [LICENSE](../../LICENSE).
