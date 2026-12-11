# Godot Task

[![Release](https://badgen.net/github/release/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/releases) [![MIT](https://badgen.net/github/license/ydipeepo/godot-task)](https://github.com/ydipeepo/godot-task/LICENSE)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh_Hans.md) | [繁體中文](README.zh_Hant.md) | [Deutsch](README.de.md) | [한국어](README.ko.md) | [Polski](README.pl.md) | [Bahasa Melayu](README.ms.md) | [தமிழ்](README.ta.md) | [Magyar](README.hu.md) | [Nederlands](README.nl.md) | [Čeština](README.cs.md) | [Suomi](README.fi.md)

Godot Task 是一個用於偽非同步程式設計的 GDScript 附加元件。它會將訊號、協程、計時器、資源載入與 HTTP 請求轉換為可等待的 `Task` 值，並可透過 `Cancel` 進行協作式取消。

```gdscript
# 等待訊號並讀取其引數。
var args: Variant = await Task.from_signal_name(self, &"completed").wait()

# 平行執行工作，並依輸入順序收集結果。
var results: Variant = await Task.wait_all_v([
	Task.delay(0.5),
	Task.from_method_name(self, &"load_data"),
	Task.http_get("https://example.com/data.json"),
])
```

需要 **Godot 4.8** 或更新版本。

## 安裝

1. 將 `addons/godot-task` 複製到專案的 `addons/` 目錄中。
2. 在 **專案 > 專案設定 > 外掛** 中啟用 **Godot Task**。
3. 此外掛會自動註冊 `_TaskAutoload` 單例。

## 文件

| 文件 | 內容 |
| --- | --- |
| [文件索引](docs/zh_Hant/index.md) | 總覽與文件地圖 |
| [概念](docs/zh_Hant/concepts.md) | Task 狀態、取消、INIT 正規化、監控 |
| [Task 參考](docs/zh_Hant/reference-task.md) | 每個 `Task` 方法、簽章、行為與使用案例 |
| [Cancel 參考](docs/zh_Hant/reference-cancel.md) | 每個 `Cancel` 方法與使用案例 |
| [自訂 Task 與 Cancel](docs/zh_Hant/reference-custom.md) | `CustomTask`、`CustomCancel`、受監控的變體 |
| [食譜](docs/zh_Hant/recipes.md) | 常見情境的可複製貼上模式 |

## 快速概覽

```gdscript
# 已完成／已取消／永遠擱置。
var a := Task.completed(123)
var b := Task.canceled()
var c := Task.never()

# 包裝方法、訊號與動態值。
var d := Task.from_method_name(self, &"do_work")
var e := Task.from_signal_name(self, &"finished")
var f := Task.from(self, &"do_work", [1, 2])

# 組合。
var all := Task.all(a, d, 7)
var first := Task.any(d, e)
var settled := Task.all_settled(a, b)

# 取消等待。
var result: Variant = await Task.delay(10.0).wait(Cancel.timeout(1.0))
```

## 授權條款

本專案的所有內容均依隨附的 🔗 [MIT](https://github.com/ydipeepo/godot-task/blob/main/LICENSE) 授權條款授權。

### 署名

不強制要求署名，但我們由衷感謝。若您希望標註來源，請署名為「Ydi」。
