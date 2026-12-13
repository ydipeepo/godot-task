[README に戻る](../../README.ja.md)

<a id="godot-task-documentation"></a>

# Godot Task のドキュメント

Godot Task は、シグナル、コルーチン、タイマー、リソースロード、HTTP リクエストを await できる単一の抽象化を提供する GDScript アドオンです。コールバックが入れ子になりがちな擬似非同期コード向けに設計されています。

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

## ドキュメントマップ

| ドキュメント | 次の場合に読む... |
| --- | --- |
| [概念](concepts.md) | 状態、キャンセル、INIT 値、監視を理解したいとき |
| [Task リファレンス](reference-task.md) | `Task` メソッド、その結果、ユースケースを調べたいとき |
| [Cancel リファレンス](reference-cancel.md) | `Cancel` ソースやキャンセルのイディオムを調べたいとき |
| [カスタムタスクとキャンセル](reference-custom.md) | 独自の `Task` または `Cancel` を実装したいとき |
| [レシピ](recipes.md) | 具体的な状況向けのパターンをコピーしたいとき |

<a id="requirements-and-installation"></a>

## 要件とインストール

* Godot **4.8** 以降。
* `addons/godot-task` をプロジェクトにコピーします。
* **プロジェクト > プロジェクト設定 > プラグイン** で **Godot Task** を有効にします。
* プラグインは `_TaskAutoload` シングルトンを自動的に追加します。

<a id="what-the-add-on-gives-you"></a>

## アドオンが提供するもの

* `Task`: 将来的に値が確定するもので、**pending**、**completed**、**canceled** の状態を持ちます。
* `Cancel`: 合成でき、時間指定でき、シグナル引数でフィルタリングできる一方向のキャンセル要求。
* `CustomTask` / `CustomCancel`: 外部イベント向けの拡張ポイント。
* `MonitoredCustomTask` / `MonitoredCustomCancel`: デッドロックを報告するカスタム実装用のタスク、キャンセル基底。
* コンビネータ: `all`、`all_settled`、`any`、`race`、`count`、`index`。
* 標準ソース: メソッド、バインド済みメソッド、シグナル、フィルタ済みシグナル、遅延、フレーム境界、リソースロード、HTTP リクエスト。

<a id="five-minute-tour"></a>

## 5 分間ツアー

<a id="await-a-value"></a>

### 値を await する

```gdscript
var value: Variant = await Task.completed(123).wait()
assert(value == 123)
```

<a id="await-a-signal"></a>

### シグナルを await する

結果は、シグナル引数を含む `Array` です。

```gdscript
signal finished(value: int)

var task := Task.from_signal_name(self, &"finished")
finished.emit(42)
var args: Variant = await task.wait()
assert(args == [42])
```

<a id="await-a-method-or-coroutine"></a>

### メソッドまたはコルーチンを await する

```gdscript
func work() -> String:
	await get_tree().create_timer(0.5).timeout
	return "done"

var result: Variant = await Task.from_method_name(self, &"work").wait()
assert(result == "done")
```

<a id="cancel-a-wait"></a>

### 待機をキャンセルする

`Cancel` を渡すと、待機**と**タスク自体がキャンセルされます。

```gdscript
var task := Task.delay(10.0)
var result: Variant = await task.wait(Cancel.timeout(1.0))
if task.is_canceled():
	print("timed out")
```

<a id="compose-tasks"></a>

### タスクを合成する

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.completed(1),
	Task.delay(0.5).then(func() -> int: return 2),
])
assert(results == [1, 2])
```

<a id="project-settings"></a>

## プロジェクト設定

プラグインは **プロジェクト > プロジェクト設定** で以下の設定を定義します:

| 設定 | デフォルト | 目的 |
| --- | --- | --- |
| `godot_task/monitor/enable` | `true` | デッドロック監視を有効にします。 |
| `godot_task/monitor/max_recursion` | `3` | デッドロック検出後の追加パトロールの最大回数。`0` は追加パトロールを無効にします。 |
| `godot_task/monitor/confirm_frames` | `2` | タスク/キャンセルが確定するまでに必要な、連続する `true` の結果の数。 |
| `godot_task/monitor/force_finalize_when_addon_exit_tree` | `true` | 終了時に残っている監視対象オブジェクトをキャンセルします。 |
| `godot_task/debug/suppress_error_message` | `false` | アドオンのエラーメッセージを抑制します。 |
| `godot_task/debug/enable_strict_method_validation` | `false` | タスク作成時にメソッドシグネチャを検証します。 |
| `godot_task/debug/enable_strict_signal_validation` | `false` | キャンセル/タスク作成時にシグナルフィルタを検証します。 |

<a id="license"></a>

## ライセンス

MIT。詳細は [LICENSE](../../LICENSE) を参照してください。
