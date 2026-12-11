# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task is a GDScript add-on for pseudo-asynchronous programming. It turns
signals, coroutines, timers, resource loads and HTTP requests into awaitable
`Task` values, with cooperative cancellation through `Cancel`.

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

Requires **Godot 4.8** or later.

## Installation

1. Copy `addons/godot-task` into your project's `addons/` directory.
2. Enable **Godot Task** in **Project > Project Settings > Plugins**.
3. The plugin registers the `_TaskAutoload` singleton automatically.

## Documentation

| Document | Contents |
| --- | --- |
| [Documentation index](docs/index.md) | Overview and documentation map |
| [Concepts](docs/concepts.md) | Task states, cancellation, INIT normalization, monitoring |
| [Task reference](docs/reference-task.md) | Every `Task` method, signature, behavior and use cases |
| [Cancel reference](docs/reference-cancel.md) | Every `Cancel` method and use cases |
| [Custom tasks and cancels](docs/reference-custom.md) | `CustomTask`, `CustomCancel`, monitored variants |
| [Recipes](docs/recipes.md) | Copy-paste patterns for common situations |

## At a glance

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

## License

All contents of this project are licensed under the attached 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) license.

### Attribution

Attribution is not required, but appreciated. If you would like to credit, please attribute to "Ydi".
