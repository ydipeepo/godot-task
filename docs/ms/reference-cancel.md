[Kembali ke indeks dokumentasi](index.md)

<a id="cancel-reference"></a>

# Rujukan Cancel

`Cancel` ialah permintaan pembatalan sehala. Ia bermula dalam keadaan tertunda, menjadi diminta sekali, dan tidak kembali kepada keadaan tertunda.

```gdscript
var cancel := Cancel.timeout(5.0)
var task := Task.delay(10.0)
var result: Variant = await task.wait(cancel)
```

Lihat [Konsep](concepts.md#cancellation) untuk semantik pembatalan.

<a id="members"></a>

## Ahli

### Cancel.SKIP

Nilai wildcard untuk argumen isyarat yang ditapis.

```gdscript
signal changed(name: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"changed", "items", Cancel.SKIP)
```

### Cancel.requested

```gdscript
signal requested
```

Dipancarkan tepat sekali apabila pembatalan diminta. Utamakan
`is_requested()` apabila permintaan itu mungkin sudah berlaku.

**Kes penggunaan**

* Jalankan pembersihan serta-merta apabila sumber pembatalan dicetuskan.
* Kemas kini UI (dayakan/lumpuhkan butang).
* Hubungkan `Cancel` ke dalam sistem lain.

<a id="method-index"></a>

## Indeks kaedah

| Kaedah | Mengembalikan | Kes penggunaan biasa |
| --- | --- | --- |
| [canceled](#cancelcanceled) | `Cancel` | Sumber yang sudah diminta. |
| [with_operators](#cancelwith_operators) | `Array` | Pembatalan manual/luaran. |
| [from_signal_name](#cancelfrom_signal_name) | `Cancel` | Batal apabila isyarat bernama dicetuskan. |
| [from_signal](#cancelfrom_signal) | `Cancel` | Batal apabila `Signal` dicetuskan. |
| [from_filtered_signal_name](#cancelfrom_filtered_signal_name) | `Cancel` | Batal pada pancaran yang sepadan. |
| [from_filtered_signal_name_v](#cancelfrom_filtered_signal_name_v) | `Cancel` | Sama, dengan penapis dalam tatasusunan. |
| [from_filtered_signal](#cancelfrom_filtered_signal) | `Cancel` | Varian ditapis untuk `Signal`. |
| [from_filtered_signal_v](#cancelfrom_filtered_signal_v) | `Cancel` | Sama, dengan penapis dalam tatasusunan. |
| [from](#cancelfrom) | `Cancel` | Normalkan nilai INIT dinamik. |
| [from_v](#cancelfrom_v) | `Cancel` | Sama, dengan tatasusunan INIT. |
| [timeout](#canceltimeout) | `Cancel` | Had masa. |
| [deferred](#canceldeferred) | `Cancel` | Batal pada penghujung bingkai semasa. |
| [merged](#cancelmerged) | `Cancel` | Gabungkan sumber pembatalan. |
| [merged_v](#cancelmerged_v) | `Cancel` | Sama, dengan tatasusunan. |
| [is_requested](#cancelis_requested) | `bool` | Baca keadaan pembatalan. |
| [get_name](#cancelget_name) | `StringName` | Nama nyahpepijat. |

<a id="creation"></a>

## Penciptaan

### Cancel.canceled

```gdscript
static func canceled() -> Cancel
```

Mencipta pembatalan yang sudah diminta.

**Kes penggunaan**

* Mewakili pembatalan segera.
* Memintas kaedah yang mengembalikan `Cancel`.
* Menguji laluan pembatalan.

```gdscript
var result: Variant = await Task.delay(10.0).wait(Cancel.canceled())
# returns immediately with null
```

### Cancel.with_operators

```gdscript
static func with_operators() -> Array
```

Mengembalikan `[cancel, request: Callable]`.

**Kes penggunaan**

* Menghubungkan peristiwa bukan isyarat (panggilan kaedah, tindakan UI).
* Membenarkan alat editor meminta pembatalan secara manual.
* Membina pembatalan tersuai tanpa kelas.

```gdscript
var opers := Cancel.with_operators()
var cancel: Cancel = opers[0]
var request: Callable = opers[1]

cancel_button.pressed.connect(request)
```

Panggil `request` sekali. Panggilan seterusnya diabaikan.

<a id="signal-sources"></a>

## Sumber isyarat

### Cancel.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Cancel
```

Meminta pembatalan apabila isyarat bernama dicetuskan.

**Kes penggunaan**

* Batalkan tugas apabila nod keluar daripada pokok atau dialog ditutup.
* Gunakan isyarat `completed` sedia ada (nama lalai).
* Ikat tunggu yang berjalan lama kepada isyarat jangka hayat.

```gdscript
var cancel := Cancel.from_signal_name(self, &"tree_exiting")
var result: Variant = await task.wait(cancel)
```

### Cancel.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Cancel
```

Meminta pembatalan apabila `Signal` dicetuskan.

**Kes penggunaan**

* Pemanggil sudah mempunyai objek isyarat.
* Majukan isyarat melalui API generik.

```gdscript
var cancel := Cancel.from_signal($Button.pressed)
```

### Cancel.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Cancel
```

Meminta pembatalan pada pancaran isyarat yang sepadan.

**Kes penggunaan**

* Batalkan hanya apabila item tertentu dibuang.
* Abaikan perubahan keadaan yang tidak berkaitan.
* Tapis mengikut id dan gunakan `Cancel.SKIP` untuk selebihnya.

```gdscript
signal removed(id: String, count: int)

var cancel := Cancel.from_filtered_signal_name(self, &"removed", "enemy", Cancel.SKIP)
```

### Cancel.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Cancel
```

Varian bukan vararg untuk tatasusunan penapis.

### Cancel.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Cancel
```

Varian ditapis yang mengambil nilai `Signal`.

### Cancel.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Cancel
```

Varian bukan vararg untuk tatasusunan penapis.

<a id="normalization"></a>

## Penormalan

### Cancel.from

```gdscript
static func from(...init: Array) -> Cancel
```

Menormalkan nilai INIT dinamik kepada pembatalan. Lihat
[jadual INIT Cancel](concepts.md#init-normalization).

**Kes penggunaan**

* Bina API pembatalan generik.
* Terima isyarat, objek, pembatalan atau penerangan tugas.
* Sokong sumber pembatalan yang disediakan oleh pemalam.

```gdscript
var cancel := Cancel.from(self, &"removed", ["enemy", Cancel.SKIP])
```

### Cancel.from_v

```gdscript
static func from_v(init: Array) -> Cancel
```

Varian bukan vararg. Hantar tatasusunan argumen yang sepatutnya diterima oleh `from`:

```gdscript
var cancel := Cancel.from_v([Cancel.deferred()])
```

<a id="timing-and-composition"></a>

## Pemasaan dan komposisi

### Cancel.timeout

```gdscript
static func timeout(timeout_: float, ignore_pause := false, ignore_time_scale := false) -> Cancel
```

Meminta pembatalan selepas `timeout_` saat. Nilai `0` atau kurang meminta
serta-merta.

**Kes penggunaan**

* Hadkan permintaan rangkaian atau tunggu yang panjang.
* Laksanakan had masa cuba semula.
* Lindungi daripada tugas tersuai yang tersekat.

```gdscript
var task := Task.from_signal_name(self, &"completed")
var result: Variant = await task.wait(Cancel.timeout(5.0))
```

### Cancel.deferred

```gdscript
static func deferred() -> Cancel
```

Meminta pembatalan pada penghujung bingkai semasa.

**Kes penggunaan**

* Batalkan selepas panggilan balik semasa selesai.
* Elakkan pembatalan semasa bekas sedang diubah suai.
* Uji tingkah laku "batal selepas satu pusingan".

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.deferred())
```

### Cancel.merged

```gdscript
static func merged(...init_array: Array) -> Cancel
```

Meminta pembatalan apabila mana-mana input meminta. `merged()` kosong sudah diminta.

**Kes penggunaan**

* Gabungkan had masa, butang batal UI dan isyarat jangka hayat.
* Benarkan beberapa sistem menghentikan tugas yang sama.
* Pusatkan sumber pembatalan untuk sesuatu skrin.

```gdscript
var cancel := Cancel.merged(
	Cancel.timeout(30.0),
	Cancel.from_signal_name(self, &"cancel_pressed"),
	Cancel.from_signal_name(self, &"tree_exiting"))
```

### Cancel.merged_v

```gdscript
static func merged_v(init_array: Array) -> Cancel
```

Varian bukan vararg untuk tatasusunan nilai INIT.

<a id="inspection"></a>

## Pemeriksaan

### Cancel.is_requested

```gdscript
func is_requested() -> bool
```

`true` selepas pembatalan diminta. Tidak pernah kembali kepada `false`.

**Kes penggunaan**

* Semak sama ada pembersihan sudah dijalankan.
* Elakkan menjadualkan lebih banyak kerja selepas pembatalan.
* Tegaskan keadaan dalam ujian.

### Cancel.get_name

```gdscript
func get_name() -> StringName
```

Mengembalikan nama nyahpepijat seperti `&"Cancel.timeout"`. Nama itu tidak unik.

**Kes penggunaan**

* Pencatatan log.
* Label penyahpepijat.
* Penegasan ujian.
