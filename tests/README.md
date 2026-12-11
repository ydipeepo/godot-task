# テスト

このリポジトリ自体が Godot プロジェクトです。テストスイートは `tests/` 配下にあり、`Test_Task.tscn` から実行されます。

## スイートを実行する

```powershell
godot --headless --path . --quit-after 3000
```

各テストクラスは1行を出力します。失敗したケースは、失敗したアサーションと件数を出力します。HTTP テストはネットワークにアクセスするため、デフォルトでは無効になっています。

## ランナーの仕組み

* `tests/Test.gd` は基底クラスです。
* テストクラスのすべての public メソッドは、`Test` 自体で定義されているヘルパーを除き、テストケースです。
* 各ケースは宣言順に実行されます。
* アサーションヘルパーは中断する代わりに失敗を記録するため、1つのケースで複数の失敗を報告できます。
* `await test.wait()` はすべてのケースを実行し、すべて成功した場合に `true` を返します。

## アサーション

| ヘルパー | チェック内容 |
| --- | --- |
| `is_true(value, message = "")` | `true` に等しい bool。 |
| `is_false(value, message = "")` | `false` に等しい bool。 |
| `is_null(value, message = "")` | `null`。 |
| `is_not_null(value, message = "")` | `null` ではない。 |
| `is_instance_of_type(value, type, message = "")` | クラス/型のインスタンス。 |
| `is_empty(value, message = "")` | 空の文字列/配列/辞書/パック配列。 |
| `is_not_empty(value, message = "")` | その逆。 |
| `are_equal(expected, value, message = "")` | 浮動小数点数/ベクトルの近似比較による等価判定。 |

## 待機ヘルパー

```gdscript
await wait_defer()               # 遅延されたアイドルターン
await wait_defer_process(3)      # 処理フレーム
await wait_defer_physics(3)      # 処理フレーム（下記の注記を参照）
await wait_delay(0.1)            # SceneTreeTimer
```

`wait_defer_physics()` は現在、対称性のために維持されており、`process_frame` を待機します。物理フレームが必要な場合は、`Task.wait_defer_physics()` を使用してください。

## テストクラスを追加する

1. `Test` を継承し、`class_name <Target>_<Method>` を指定した `tests/<Target>_<Method>.gd` を作成します。
2. 既存のファイルに合わせて、説明的な日本語名のテストメソッドを追加します。
3. クラスを `Test_Task.gd`（`test_set`）に登録します。
4. 同じ名前で `unique_name_in_owner = true` を設定した `CheckBox` ノードを `Test_Task.tscn` に追加します。

```gdscript
class_name Task_Example extends Test

func 状態遷移() -> void:
	var task := Task.completed(123)
	if not is_not_null(task):
		return
	is_true(task.is_completed())
	are_equal(123, await task.wait())
```

## テストパターン

### 完了とキャンセルを検証する

```gdscript
var task := Task.completed(123)
is_true(task.is_completed())
are_equal(123, await task.wait())

var canceled := Task.canceled()
is_true(canceled.is_canceled())
is_null(await canceled.wait())
```

### 保留中のタスクをテストする

```gdscript
var task := Task.delay(0.1)
is_true(task.is_pending())
is_true(task.is_completed() == false)
are_equal(0.1, await task.wait())
is_true(task.is_completed())
```

### キャンセルをテストする

```gdscript
var task := Task.delay(10.0)
is_null(await task.wait(Cancel.canceled()))
is_true(task.is_canceled())
```

### カスタムタスクをテストする

クリーンアップや監視付きのデッドロック検出を含む完全な例については、`tests/CustomTask_Base.gd` と `tests/CustomCancel_Base.gd` を参照してください。

## よくある落とし穴

### `await` を含む評価順序

引数は呼び出しの前に左から右へ評価されます。待機結果と比較する場合は、`await` の前に変化する値を読み取らないでください：

```gdscript
# 誤り: 待機前に delta を読み取り、次フレームの delta と比較しています。
are_equal(get_process_delta_time(), await Task.wait_defer_idle_frame())

# 正しい: 待機結果を先に取得します。
var result: Variant = await Task.wait_defer_idle_frame()
are_equal(get_process_delta_time(), result)
```

### 完了した null 結果はキャンセルではない

```gdscript
var task := Task.completed(null)
var result: Variant = await task.wait()
is_null(result)
is_true(task.is_completed())
is_true(task.is_canceled() == false)
```

### 保留中のタスクにはキャンセルソースが必要

```gdscript
# これはテストを停止させます:
# await Task.never().wait()

# キャンセルで上限を設定します:
is_null(await Task.never().wait(Cancel.timeout(0.0)))
```

### `await` をまたいで正確なフレームデルタを比較しない

フレームデルタは変動します。`await` の後に取得した値と比較するか、結果が浮動小数点数であることだけをアサートしてください。

## HTTP テスト

HTTP テストクラスはすべてのメソッドに対して存在しますが、デフォルトでは `test_set` から除外されています。実行するには、`Test_Task.gd` 内のブロックを一時的に有効にしてください：

```gdscript
if true:
	test_set.append_array([
		Task_HTTPGet,
		Task_HTTPHead,
		Task_HTTPPost,
		Task_HTTPPut,
		Task_HTTPDelete,
		Task_HTTPOptions,
		Task_HTTPPatch,
	])
```

ネットワークアクセスが必要で、遅かったり不安定だったりする場合があります。
