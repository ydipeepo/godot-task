# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task 是一个用于伪异步编程的 GDScript 插件。它将信号、协程、计时器、资源加载和 HTTP 请求转换为可等待的 `Task` 值，并通过 `Cancel` 提供协作式取消。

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

需要 **Godot 4.8** 或更高版本。

## 安装

1. 将 `addons/godot-task` 复制到项目的 `addons/` 目录中。
2. 在 **项目 > 项目设置 > 插件** 中启用 **Godot Task**。
3. 该插件会自动注册 `_TaskAutoload` 单例。

## 文档

| 文档 | 内容 |
| --- | --- |
| [文档索引](docs/zh_Hans/index.md) | 概述与文档导航 |
| [概念](docs/zh_Hans/concepts.md) | 任务状态、取消、INIT 规范化、监控 |
| [Task 参考](docs/zh_Hans/reference-task.md) | 每个 `Task` 方法、签名、行为和用例 |
| [Cancel 参考](docs/zh_Hans/reference-cancel.md) | 每个 `Cancel` 方法及用例 |
| [自定义任务与取消](docs/zh_Hans/reference-custom.md) | `CustomTask`、`CustomCancel`、受监控变体 |
| [配方](docs/zh_Hans/recipes.md) | 针对常见情况的复制粘贴模式 |

## 快速概览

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

## 许可证

本项目所有内容均根据随附的 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) 许可证授权。

### 署名

署名并非必需，但我们将不胜感激。如果您愿意致谢，请署名 "Ydi"。
