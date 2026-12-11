# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task ialah add-on GDScript untuk pengaturcaraan pseudo-asinkron. Ia mengubah isyarat, korutin, pemasa, pemuatan sumber dan permintaan HTTP menjadi nilai `Task` yang boleh ditunggu, dengan pembatalan koperatif melalui `Cancel`.

```gdscript
# Wait for a signal and read its arguments.
var args: Variant = await Task.from_signal_name(self, &"completed").wait()

# Run work in parallel and collect the results in input order.
var results: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_method_name(self, &"load_data"),
	Task.http_get("https://example.com/data.json"),
])
```

Memerlukan **Godot 4.8** atau lebih baru.

## Pemasangan

1. Salin `addons/godot-task` ke dalam direktori `addons/` projek anda.
2. Dayakan **Godot Task** dalam **Project > Project Settings > Plugins**.
3. Pemalam ini mendaftarkan singleton `_TaskAutoload` secara automatik.

## Dokumentasi

| Dokumen | Kandungan |
| --- | --- |
| [Indeks dokumentasi](docs/ms/index.md) | Gambaran keseluruhan dan peta dokumentasi |
| [Konsep](docs/ms/concepts.md) | Keadaan Task, pembatalan, normalisasi INIT, pemantauan |
| [Rujukan Task](docs/ms/reference-task.md) | Setiap kaedah, tandatangan, tingkah laku dan kes penggunaan `Task` |
| [Rujukan Cancel](docs/ms/reference-cancel.md) | Setiap kaedah dan kes penggunaan `Cancel` |
| [Task tersuai dan pembatalan tersuai](docs/ms/reference-custom.md) | `CustomTask`, `CustomCancel`, varian yang dipantau |
| [Resipi](docs/ms/recipes.md) | Corak salin-tampal untuk situasi biasa |

## Gambaran ringkas

```gdscript
# Completed / canceled / pending forever.
var a := Task.completed(123)
var b := Task.canceled()
var c := Task.never()

# Wrap methods, signals and dynamic values.
var d := Task.from_method_name(self, &"do_work")
var e := Task.from_signal_name(self, &"finished")
var f := Task.from(self, &"do_work", [1, 2])

# Compose.
var all := Task.all(a, d, 7)
var first := Task.any(d, e)
var settled := Task.all_settled(a, b)

# Cancel a wait.
var result: Variant = await Task.delay(10.0).wait(Cancel.timeout(1.0))
```

## Lesen

Semua kandungan projek ini dilesenkan di bawah lesen 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) yang dilampirkan.

### Atribusi

Atribusi tidak diwajibkan, tetapi dihargai. Jika anda ingin memberikan kredit, sila atribusikan kepada "Ydi".
