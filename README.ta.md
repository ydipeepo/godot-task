# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task என்பது போலி-அசிங்க்ரனஸ் நிரலாக்கத்திற்கான GDScript துணைக்கூறு ஆகும். இது சிக்னல்கள், கோரூட்டின்கள், டைமர்கள், வள ஏற்றுதல்கள் மற்றும் HTTP கோரிக்கைகளை காத்திருக்கக்கூடிய `Task` மதிப்புகளாக மாற்றுகிறது; `Cancel` மூலம் கூட்டுறவு ரத்துசெய்தலையும் வழங்குகிறது.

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

**Godot 4.8** அல்லது அதற்குப் பிந்தைய பதிப்பு தேவை.

## நிறுவல்

1. `addons/godot-task`-ஐ உங்கள் திட்டத்தின் `addons/` கோப்பகத்திற்குள் நகலெடுக்கவும்.
2. **Project > Project Settings > Plugins** பகுதியில் **Godot Task**-ஐ இயக்கவும்.
3. செருகுநிரல் `_TaskAutoload` சிங்கிள்டனைத் தானாகவே பதிவு செய்கிறது.

## ஆவணங்கள்

| ஆவணம் | உள்ளடக்கம் |
| --- | --- |
| [ஆவணக் குறியீடு](docs/ta/index.md) | மேலோட்டம் மற்றும் ஆவண வரைபடம் |
| [கருத்துகள்](docs/ta/concepts.md) | Task நிலைகள், ரத்துசெய்தல், INIT இயல்பாக்கம், கண்காணிப்பு |
| [Task குறிப்பு](docs/ta/reference-task.md) | ஒவ்வொரு `Task` முறை, கையொப்பம், நடத்தை மற்றும் பயன்பாட்டு நிகழ்வுகள் |
| [Cancel குறிப்பு](docs/ta/reference-cancel.md) | ஒவ்வொரு `Cancel` முறை மற்றும் பயன்பாட்டு நிகழ்வுகள் |
| [தனிப்பயன் பணிகள் மற்றும் ரத்துசெய்தல்கள்](docs/ta/reference-custom.md) | `CustomTask`, `CustomCancel`, கண்காணிக்கப்பட்ட மாறுபாடுகள் |
| [செய்முறைகள்](docs/ta/recipes.md) | பொதுவான சூழ்நிலைகளுக்கான நகலெடுத்து ஒட்டும் வடிவங்கள் |

## ஒரு பார்வையில்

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

## உரிமம்

இந்தத் திட்டத்தின் அனைத்து உள்ளடக்கங்களும் இணைக்கப்பட்டுள்ள 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) உரிமத்தின் கீழ் வழங்கப்பட்டுள்ளன.

### அங்கீகாரம்

அங்கீகாரம் கட்டாயமில்லை, ஆனால் பாராட்டத்தக்கது. நீங்கள் நன்றி கூற விரும்பினால், தயவுசெய்து "Ydi" என்பவருக்கு அங்கீகாரம் அளிக்கவும்.
