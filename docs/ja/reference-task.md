[ドキュメント索引に戻る](index.md)

<a id="task-reference"></a>

# Task リファレンス

`Task` は、協調的キャンセルソースを伴う、将来確定する値を表す `Awaitable` です。状態モデルについては[概念](concepts.md)を参照してください。

```gdscript
var result: Variant = await task.wait(cancel)
```

`wait()` が戻った後、タスクは常に完了またはキャンセルされています。完了したタスクはその結果を返し、キャンセルされたタスクは `null` を返します。

<a id="constants"></a>

## 定数

| 定数 | 目的 |
| --- | --- |
| `Task.STATE_PENDING` | 保留中で、待機者なし。 |
| `Task.STATE_PENDING_WITH_WAITERS` | 保留中で、1 人以上の待機者あり。 |
| `Task.STATE_COMPLETED` | 完了。結果が利用可能。 |
| `Task.STATE_CANCELED` | キャンセル済み。結果なし。 |
| `Task.SKIP` | フィルタ付きシグナル引数用のワイルドカード。 |

<a id="method-index"></a>

## メソッド一覧

| メソッド | 戻り値 | 典型的なユースケース |
| --- | --- | --- |
| [completed](#taskcompleted) | `Task` | 既知の値をラップする。 |
| [canceled](#taskcanceled) | `Task` | 失敗または即時キャンセルを表す。 |
| [never](#tasknever) | `Task` | キャンセルが到着するまでブランチを保留状態に保つ。 |
| [with_operators](#taskwith_operators) | `Array` | コールバック/手動完了をブリッジする。 |
| [from_method_name](#taskfrom_method_name) | `Task` | 名前でメソッドまたはコルーチンを待機する。 |
| [from_method](#taskfrom_method) | `Task` | `Callable` またはラムダを待機する。 |
| [from_bound_method_name](#taskfrom_bound_method_name) | `Task` | 固定引数付きの名前付きメソッドを待機する。 |
| [from_bound_method_name_v](#taskfrom_bound_method_name_v) | `Task` | 同様。引数を配列で指定する。 |
| [from_bound_method](#taskfrom_bound_method) | `Task` | 固定引数付きの callable を待機する。 |
| [from_bound_method_v](#taskfrom_bound_method_v) | `Task` | 同様。引数を配列で指定する。 |
| [from_signal_name](#taskfrom_signal_name) | `Task` | 名前付きシグナルを待機する。 |
| [from_signal](#taskfrom_signal) | `Task` | `Signal` 値を待機する。 |
| [from_filtered_signal_name](#taskfrom_filtered_signal_name) | `Task` | 一致するシグナル発火を待機する。 |
| [from_filtered_signal_name_v](#taskfrom_filtered_signal_name_v) | `Task` | 同様。フィルタを配列で指定する。 |
| [from_filtered_signal](#taskfrom_filtered_signal) | `Task` | 一致する `Signal` を待機する。 |
| [from_filtered_signal_v](#taskfrom_filtered_signal_v) | `Task` | 同様。フィルタを配列で指定する。 |
| [from](#taskfrom) | `Task` | 動的な INIT 値を正規化する。 |
| [from_v](#taskfrom_v) | `Task` | 同様。INIT を配列で指定する。 |
| [then_method_name](#taskthen_method_name) | `Task` | 名前付きメソッドで継続する。 |
| [then_method](#taskthen_method) | `Task` | callable で継続する。 |
| [then_bound_method_name](#taskthen_bound_method_name) | `Task` | バインドされた名前付きメソッドで継続する。 |
| [then_bound_method_name_v](#taskthen_bound_method_name_v) | `Task` | 同様。引数を配列で指定する。 |
| [then_bound_method](#taskthen_bound_method) | `Task` | バインドされた callable で継続する。 |
| [then_bound_method_v](#taskthen_bound_method_v) | `Task` | 同様。引数を配列で指定する。 |
| [then](#taskthen) | `Task` | 動的な継続を正規化する。 |
| [then_v](#taskthen_v) | `Task` | 同様。継続を配列で指定する。 |
| [all](#taskall) | `Task` | すべての結果を待機する。 |
| [all_v](#taskall_v) | `Task` | 同様。配列で指定する。 |
| [all_settled](#taskall_settled) | `Task` | すべての結果を待機する。 |
| [all_settled_v](#taskall_settled_v) | `Task` | 同様。配列で指定する。 |
| [any](#taskany) | `Task` | 最初に完了した結果を待機する。 |
| [any_v](#taskany_v) | `Task` | 同様。配列で指定する。 |
| [race](#taskrace) | `Task` | 最初に確定したタスクを待機する。 |
| [race_v](#taskrace_v) | `Task` | 同様。配列で指定する。 |
| [count](#taskcount) | `Task` | 完了した入力の数を数える。 |
| [count_v](#taskcount_v) | `Task` | 同様。配列で指定する。 |
| [index](#taskindex) | `Task` | 最初に完了した入力のインデックス。 |
| [index_v](#taskindex_v) | `Task` | 同様。配列で指定する。 |
| [delay](#taskdelay) | `Task` | 指定した秒数スリープする。 |
| [defer](#taskdefer) | `Task` | 遅延キューの末尾で再開する。 |
| [defer_idle_frame](#taskdefer_idle_frame) | `Task` | 次のアイドルフレームの開始時に再開する。 |
| [defer_idle](#taskdefer_idle) | `Task` | 次のアイドルフレームの終了時に再開する。 |
| [defer_physics_frame](#taskdefer_physics_frame) | `Task` | 次の物理フレームの開始時に再開する。 |
| [defer_physics](#taskdefer_physics) | `Task` | 次の物理フレームの終了時に再開する。 |
| [unwrap](#taskunwrap) | `Task` | ネストされた awaitable の結果を平坦化する。 |
| [load](#taskload) | `Task` | ワーカースレッドでリソースを読み込む。 |
| [http_get](#taskhttp_get) | `Task` | HTTP GET。 |
| [http_head](#taskhttp_head) | `Task` | HTTP HEAD。 |
| [http_post](#taskhttp_post) | `Task` | HTTP POST。 |
| [http_put](#taskhttp_put) | `Task` | HTTP PUT。 |
| [http_delete](#taskhttp_delete) | `Task` | HTTP DELETE。 |
| [http_options](#taskhttp_options) | `Task` | HTTP OPTIONS。 |
| [http_patch](#taskhttp_patch) | `Task` | HTTP PATCH。 |
| [wait_all_v](#taskwait_all_v) | `Variant` | 1 回の呼び出しで `all_v` を待機する。 |
| [wait_all_settled_v](#taskwait_all_settled_v) | `Variant` | 1 回の呼び出しで `all_settled_v` を待機する。 |
| [wait_any_v](#taskwait_any_v) | `Variant` | 1 回の呼び出しで `any_v` を待機する。 |
| [wait_race_v](#taskwait_race_v) | `Variant` | 1 回の呼び出しで `race_v` を待機する。 |
| [wait_count_v](#taskwait_count_v) | `Variant` | 1 回の呼び出しで `count_v` を待機する。 |
| [wait_index_v](#taskwait_index_v) | `Variant` | 1 回の呼び出しで `index_v` を待機する。 |
| [wait_delay](#taskwait_delay) | `Variant` | 1 回の呼び出しで `delay` を待機する。 |
| [wait_defer](#taskwait_defer) | `Variant` | 1 回の呼び出しで `defer` を待機する。 |
| [wait_defer_idle_frame](#taskwait_defer_idle_frame) | `Variant` | 1 回の呼び出しで `defer_idle_frame` を待機する。 |
| [wait_defer_idle](#taskwait_defer_idle) | `Variant` | 1 回の呼び出しで `defer_idle` を待機する。 |
| [wait_defer_physics_frame](#taskwait_defer_physics_frame) | `Variant` | 1 回の呼び出しで `defer_physics_frame` を待機する。 |
| [wait_defer_physics](#taskwait_defer_physics) | `Variant` | 1 回の呼び出しで `defer_physics` を待機する。 |
| [wait](#taskwait) | `Variant` | このタスクを待機する。 |
| [is_pending](#taskis_pending) | `bool` | 保留状態を判定する。 |
| [is_completed](#taskis_completed) | `bool` | 完了状態を判定する。 |
| [is_canceled](#taskis_canceled) | `bool` | キャンセル状態を判定する。 |
| [get_state](#taskget_state) | `int` | 正確な状態定数を読み取る。 |
| [get_name](#taskget_name) | `StringName` | デバッグ名を読み取る。 |

<a id="creation"></a>

## 作成

### Task.completed

```gdscript
static func completed(result: Variant = null) -> Task
```

すでに完了したタスクを作成します。

**ユースケース**

* 本来 `Task` を返す関数から同期的な値を返す。
* `then` チェーンを開始する。
* デフォルト値またはフォールバック値を提供する。
* 待機を必要としないテストを書く。

```gdscript
func get_config() -> Task:
	return Task.completed({"volume": 0.8})
```

### Task.canceled

```gdscript
static func canceled() -> Task
```

すでにキャンセルされたタスクを作成します。`wait()` は `null` を返します。

**ユースケース**

* 失敗した検証または利用できない操作を表す。
* チェーンをショートサーキットする。
* キャンセル経路をテストする。

```gdscript
func get_user(id: int) -> Task:
	if id <= 0:
		return Task.canceled()
	return Task.from_method_name(self, &"fetch_user").then_bound_method_name(self, &"parse_user", id)
```

### Task.never

```gdscript
static func never() -> Task
```

単独では決して完了しないタスクを作成します。

**ユースケース**

* 別のソースがキャンセルするまでブランチを保留状態に保つ。
* タイムアウトとキャンセルの動作をテストする。
* コンポジション内のプレースホルダースロットを保持する。

```gdscript
var task := Task.never()
var result: Variant = await task.wait(Cancel.timeout(1.0))
# result == null; task.is_canceled() == true
```

### Task.with_operators

```gdscript
static func with_operators() -> Array
```

`[task, complete: Callable, cancel: Callable]` を返します。

**ユースケース**

* コールバックを通じて完了を通知する API をラップする。
* エディタツールからタスクを手動で完了できるようにする。
* クラスを使わずにカスタムイベントブリッジを構築する。

```gdscript
var opers := Task.with_operators()
var task: Task = opers[0]
var complete: Callable = opers[1]
var cancel: Callable = opers[2]

some_api.finished.connect(func(value): complete.call(value))
some_api.failed.connect(func(): cancel.call())

var result: Variant = await task.wait()
```

`complete` / `cancel` のいずれかを正確に 1 回だけ呼び出してください。

<a id="methods-and-callables"></a>

## メソッドと Callable

### Task.from_method_name

```gdscript
static func from_method_name(object: Object, method_name := &"wait") -> Task
```

名前付きメソッドを呼び出し、その戻り値を結果として使用します。追加の `Callable` 引数を 1 つ取るメソッドには、そのタスクのキャンセル用 Callable が渡されます。

**ユースケース**

* `load_level()` などの既存のコルーチンをラップする。
* `wait()` メソッドという一般的な慣習（デフォルト名）に従う。
* 長時間実行されるメソッドを合成可能な値に変換する。

```gdscript
var task := Task.from_method_name(self, &"load_level")
var level: Variant = await task.wait(Cancel.timeout(10.0))
```

### Task.from_method

```gdscript
static func from_method(method: Callable) -> Task
```

`Callable` を直接呼び出します。

**ユースケース**

* インラインラムダを使用する。
* 変数に保存された callable をラップする。
* callable がすでにオブジェクト参照を保持している場合に、別途参照を保持しない。

```gdscript
var task := Task.from_method(func() -> int:
	await get_tree().create_timer(0.5).timeout
	return 123)
```

### Task.from_bound_method_name

```gdscript
static func from_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

引数を先頭に付加して名前付きメソッドを呼び出します。

**ユースケース**

* パラメータ化されたメソッドを再利用する。
* 部分適用（`load("a")`、`load("b")`）。
* コンポジション内の呼び出し箇所を短く保つ。

```gdscript
var task := Task.from_bound_method_name(self, &"load_level", "res://level_1.tscn")
```

### Task.from_bound_method_name_v

```gdscript
static func from_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

引数配列用の非可変長引数バリアントです。引数を動的に構築する場合に使用します。

### Task.from_bound_method

```gdscript
static func from_bound_method(method: Callable, ...bind_args: Array) -> Task
```

引数を先頭に付加して callable を呼び出します。

**ユースケース**

* レシーバーと引数をラムダにバインドする。
* 汎用 callable を引数なしの操作に変換する。

### Task.from_bound_method_v

```gdscript
static func from_bound_method_v(method: Callable, bind_args: Array) -> Task
```

引数配列用の非可変長引数バリアントです。

<a id="signals"></a>

## シグナル

### Task.from_signal_name

```gdscript
static func from_signal_name(object: Object, signal_name := &"completed") -> Task
```

名前付きシグナルの次の発火を待機します。結果はシグナル引数の `Array` です。

**ユースケース**

* 単発の通知を待機する。
* UI/アニメーション/オーディオの完了シグナルを待機する。
* `completed` シグナルという慣習（デフォルト名）に従う。

```gdscript
var task := Task.from_signal_name(self, &"animation_finished")
var args: Variant = await task.wait()
```

### Task.from_signal

```gdscript
static func from_signal(signal_: Signal) -> Task
```

`Signal` 値を待機します。

**ユースケース**

* 呼び出し側がすでにシグナルオブジェクトを保持している。
* 汎用 API を通じてシグナルを渡す。

```gdscript
var task := Task.from_signal($AnimationPlayer.animation_finished)
```

### Task.from_filtered_signal_name

```gdscript
static func from_filtered_signal_name(object: Object, signal_name: StringName, ...filter_args: Array) -> Task
```

引数がフィルタに一致するシグナル発火を待機します。

**ユースケース**

* 特定のエンティティ ID を待機する。
* 特定の状態遷移を待機する。
* 無関係な発火を無視する。

```gdscript
signal hit(target: String, damage: int)

var task := Task.from_filtered_signal_name(self, &"hit", "player", Task.SKIP)
```

### Task.from_filtered_signal_name_v

```gdscript
static func from_filtered_signal_name_v(object: Object, signal_name: StringName, filter_args: Array) -> Task
```

フィルタ配列用の非可変長引数バリアントです。

### Task.from_filtered_signal

```gdscript
static func from_filtered_signal(signal_: Signal, ...filter_args: Array) -> Task
```

`Signal` 値を受け取るフィルタ付きバリアントです。

### Task.from_filtered_signal_v

```gdscript
static func from_filtered_signal_v(signal_: Signal, filter_args: Array) -> Task
```

フィルタ配列用の非可変長引数バリアントです。

<a id="normalization"></a>

## 正規化

### Task.from

```gdscript
static func from(...init: Array) -> Task
```

動的な INIT 値をタスクに正規化します。詳細は [INIT テーブル](concepts.md#init-normalization) を参照してください。

**ユースケース**

* 値、callable、シグナル、タスクを受け取る汎用 API を構築する。
* 設定をタスクソースにデシリアライズする。
* プラグイン提供のタスク記述をサポートする。

```gdscript
var task := Task.from(self, &"load_level", ["res://level_1.tscn"])
```

### Task.from_v

```gdscript
static func from_v(init: Variant) -> Task
```

`from` の非可変長引数バリアントです。

```gdscript
var task := Task.from_v([self, &"load_level", ["res://level_1.tscn"]])
```

<a id="continuations"></a>

## 継続

### Task.then_method_name

```gdscript
func then_method_name(object: Object, method_name: StringName) -> Task
```

このタスクの完了後に名前付きメソッドを実行します。

**ユースケース**

* 逐次パイプライン: 読み込み → 解析 → 適用。
* await をネストせずに結果を後処理する。
* 各ステップを名前付きメソッドとして保つ。

```gdscript
var task := Task
	.from_method_name(self, &"download")
	.then_method_name(self, &"parse")
	.then_method_name(self, &"apply")
var result: Variant = await task.wait()
```

このタスクがキャンセルされると、継続は呼び出されず、返されたタスクはキャンセルされます。

### Task.then_method

```gdscript
func then_method(method: Callable) -> Task
```

このタスクの完了後に callable を実行します。

**ユースケース**

* インライン変換。
* 結果を別の形に変換する。
* 前の結果を必要とするコルーチンを開始する。

```gdscript
var task := Task.completed(2).then_method(func(value: int) -> int:
	return value * 10)
```

### Task.then_bound_method_name

```gdscript
func then_bound_method_name(object: Object, method_name: StringName, ...bind_args: Array) -> Task
```

完了後に、引数を先頭に付加して名前付きメソッドを実行します。

**ユースケース**

* パラメータ化された後処理メソッドを再利用する。
* 設定を次のステップに渡す。

### Task.then_bound_method_name_v

```gdscript
func then_bound_method_name_v(object: Object, method_name: StringName, bind_args: Array) -> Task
```

引数配列用の非可変長引数バリアントです。

### Task.then_bound_method

```gdscript
func then_bound_method(method: Callable, ...bind_args: Array) -> Task
```

完了後に、引数を先頭に付加して callable を実行します。

### Task.then_bound_method_v

```gdscript
func then_bound_method_v(method: Callable, bind_args: Array) -> Task
```

引数配列用の非可変長引数バリアントです。

### Task.then

```gdscript
func then(...init: Array) -> Task
```

動的な継続を正規化します。値、タスク、`wait()` メソッドを持つオブジェクト、callable、または複合記述を受け取ります。

**ユースケース**

* データからパイプラインを構築する。
* 処理が不要な場合はプレーンな値で継続する。
* 適切な `then_*` バリアントにディスパッチする。

```gdscript
var task := Task.completed(2).then(self, &"apply", [10])
```

### Task.then_v

```gdscript
func then_v(init: Variant) -> Task
```

`then` の非可変長引数バリアントです。

```gdscript
var task := Task.completed(2).then_v([self, &"apply", [10]])
```

<a id="combinators"></a>

## コンビネータ

### Task.all

```gdscript
static func all(...init_array: Array) -> Task
```

すべての入力が完了するまで待機します。結果: 入力順の結果からなる `Array`。いずれかの入力がキャンセルされるとキャンセルされます。空の入力は `[]` で完了します。

**ユースケース**

* 独立した処理を並列実行する。
* シーンに入る前に複数のリソースを読み込む。
* 複数のサービスから結果を収集する。

```gdscript
var results: Variant = await Task.wait_all_v([
	Task.load("res://a.tscn", &"PackedScene"),
	Task.load("res://b.tscn", &"PackedScene"),
])
```

### Task.all_v

```gdscript
static func all_v(init_array: Array) -> Task
```

`all` の非可変長引数バリアントです。

### Task.all_settled

```gdscript
static func all_settled(...init_array: Array) -> Task
```

すべての入力が完了またはキャンセルされるまで待機します。結果: `Task` オブジェクトの `Array`。入力が原因でキャンセルされることはありません。

**ユースケース**

* 一部が失敗しても、すべてのクリーンアップまたは検証ステップを実行する。
* 項目ごとの成功/失敗を報告する。
* バッチを中止せずに失敗を検査する。

```gdscript
var tasks: Variant = await Task.wait_all_settled_v([a, b, c])
for task: Task in tasks:
	print(task.is_completed(), " ", task.is_canceled())
```

### Task.all_settled_v

```gdscript
static func all_settled_v(init_array: Array) -> Task
```

`all_settled` の非可変長引数バリアントです。

### Task.any

```gdscript
static func any(...init_array: Array) -> Task
```

最初に**完了**した入力の結果で完了します。すべての入力がキャンセルされるとキャンセルされます。空の入力はキャンセルされます。

**ユースケース**

* 最速の成功応答を採用する。
* 複数のミラーまたはキャッシュを試す。
* 複数の代替シグナルのうち 1 つを待機する。

```gdscript
var result: Variant = await Task.wait_any_v([
	Task.http_get("https://primary.example/data"),
	Task.http_get("https://backup.example/data"),
])
```

### Task.any_v

```gdscript
static func any_v(init_array: Array) -> Task
```

`any` の非可変長引数バリアントです。

### Task.race

```gdscript
static func race(...init_array: Array) -> Task
```

最初の入力が**確定**した時点で完了します。その入力がキャンセルされていても同様です。結果は、確定した入力を表す `Task` です。空の入力は永久に保留状態のままです。

**ユースケース**

* どの操作が最初に終了したかを、失敗も含めて検出する。
* 失敗も情報となる「最初に終了したもの」パターンを実装する。
* 保留中の空の race に上限を設ける必要がある場合は `Cancel.timeout` と組み合わせる。

```gdscript
var winner: Variant = await Task.wait_race_v([a, b])
if winner.is_completed():
	print(await winner.wait())
elif winner.is_canceled():
	print("first operation failed")
```

### Task.race_v

```gdscript
static func race_v(init_array: Array) -> Task
```

`race` の非可変長引数バリアントです。

### Task.count

```gdscript
static func count(...init_array: Array) -> Task
```

すべての入力が確定するまで待機し、完了した入力の数を返します。

**ユースケース**

* N 個の操作のうち何個が成功したかを報告する。
* 部分的な成功をスコア化する。
* 各タスクを保持せずにバッチ結果を集計する。

```gdscript
var succeeded: Variant = await Task.wait_count_v([a, b, c])
```

### Task.count_v

```gdscript
static func count_v(init_array: Array) -> Task
```

`count` の非可変長引数バリアントです。

### Task.index

```gdscript
static func index(...init_array: Array) -> Task
```

最初に完了した入力の 0 始まりのインデックスで完了します。すべての入力がキャンセルされるとキャンセルされます。空の入力はキャンセルされます。

**ユースケース**

* どの代替案が成功したかを知る。
* 位置によって一致するリソースまたはエンドポイントを選択する。
* どのシグナルが最初に発火したかを診断する。

```gdscript
var index: Variant = await Task.wait_index_v([a, b, c])
if index == 1:
	print("b completed first")
```

### Task.index_v

```gdscript
static func index_v(init_array: Array) -> Task
```

`index` の非可変長引数バリアントです。

<a id="timing"></a>

## タイミング

### Task.delay

```gdscript
static func delay(timeout: float, ignore_pause := false, ignore_time_scale := false) -> Task
```

`timeout` 秒待機します。結果は `timeout` です。負のタイムアウトはキャンセルされます。0 は即座に `0.0` で完了します。

**ユースケース**

* ペーシング: クールダウン、アニメーション遅延、リトライのバックオフ。
* `Task.any` を使ってタイムアウト後のフォールバックを提供する。
* `Cancel.timeout` で待機対象のタスク自体をキャンセルする。
* パイプラインを継続する前に遅延を挿入する。

```gdscript
await Task.wait_delay(0.5)
await Task.wait_delay(1.0, true, true) # ignore pause and time scale
```

### Task.defer

```gdscript
static func defer() -> Task
```

現在の遅延呼び出しキューの末尾で完了します。結果: `null`。

**ユースケース**

* 継続する前に、現在のシグナル/コールバックを終了させる。
* 変更中のコンテナに再入しない。
* 長い同期ループを複数のターンに分割する。

### Task.defer_idle_frame

```gdscript
static func defer_idle_frame() -> Task
```

次のアイドルフレームの開始時に完了します。結果: プロセスデルタ。

**ユースケース**

* 1 フレームのレンダリングを待機する。
* `_process` 駆動のビジュアルと同期する。
* テストでのタイミング測定。

### Task.defer_idle

```gdscript
static func defer_idle() -> Task
```

次のアイドルフレームの終了時に完了します。結果: プロセスデルタ。

**ユースケース**

* そのフレームのすべてのアイドル処理が実行されるまで待機する。
* レイアウト/アニメーションの更新が落ち着くまで処理を遅延させる。

### Task.defer_physics_frame

```gdscript
static func defer_physics_frame() -> Task
```

次の物理フレームの開始時に完了します。結果: 物理デルタ。

**ユースケース**

* 物理処理と同期する。
* 物理フレームのタイミングを測定する。

### Task.defer_physics

```gdscript
static func defer_physics() -> Task
```

次の物理フレームの終了時に完了します。結果: 物理デルタ。

**ユースケース**

* 継続する前に物理演算の解決を待機する。
* 物理コールバックの後まで変更を遅延させる。

<a id="results"></a>

## 結果

### Task.unwrap

```gdscript
func unwrap(depth := 1) -> Task
```

ネストされた `Awaitable` の結果をアンラップします。`0` はアンラップせずに現在のタスクをラップします。負の深さはキャンセルされます。

**ユースケース**

* メソッドが `Task` を返し、呼び出し側がその値を必要とする。
* ネストされたコンポジションを平坦化する。
* 異種の API を正規化する。

```gdscript
var value: Variant = await Task
	.completed(Task.completed(123))
	.unwrap()
	.wait()
```

## I/O

### Task.load

```gdscript
static func load(resource_path: String, resource_type: StringName, cache_mode := ResourceLoader.CACHE_MODE_IGNORE) -> Task
```

ワーカースレッドでリソースを読み込みます。リソースで完了するか、エラー時はキャンセルされます。

**ユースケース**

* メインスレッドをブロックせずにシーン/リソースを読み込む。
* `all` を使って複数のリソースを並列に読み込む。
* 遷移前にアセットをプリロードする。

```gdscript
var packed: Variant = await Task.load("res://level.tscn", &"PackedScene").wait()
var level: Node = (packed as PackedScene).instantiate()
```

HTTP ファクトリは同じ結果形式を共有します:

```gdscript
{
	&"status_code": 200,
	&"headers": PackedStringArray(...),
	&"body": PackedByteArray(...),
}
```

負のタイムアウトはキャンセルされます。`0` はタイムアウトなしを意味します。`404` などのエラーステータスコードでも応答付きで完了します。キャンセルされるのはリクエスト失敗とタイムアウトのみです。

### Task.http_get

```gdscript
static func http_get(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**ユースケース:** JSON/API データを取得する、エンドポイントをポーリングする、ファイルをダウンロードする。

```gdscript
var response: Variant = await Task.http_get("https://example.com/api", [], 5.0).wait()
if response.status_code != 200:
	push_warning(response.body.get_string_from_utf8())
else:
	var data: Variant = JSON.parse_string(response.body.get_string_from_utf8())
```

### Task.http_head

```gdscript
static func http_head(url: String, headers: PackedStringArray = [], timeout := 0.0) -> Task
```

**ユースケース:** リソースが存在するか確認する、ボディをダウンロードせずにヘッダーを読み取る。

### Task.http_post

```gdscript
static func http_post(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**ユースケース:** フォームを送信する、リソースを作成する、JSON を送信する（`body` は文字列）。

### Task.http_put

```gdscript
static func http_put(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**ユースケース:** リソースを置き換える、ドキュメント全体をアップロードする。

### Task.http_delete

```gdscript
static func http_delete(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**ユースケース:** リソースを削除する、削除リクエストとともにボディを送信する。

### Task.http_options

```gdscript
static func http_options(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**ユースケース:** 許可されたメソッドを検出する（CORS 形式のプリフライト）、API の機能を検査する。

### Task.http_patch

```gdscript
static func http_patch(url: String, headers: PackedStringArray = [], body := "", timeout := 0.0) -> Task
```

**ユースケース:** リソースを部分的に更新する、最小限の変更ドキュメントを送信する。

<a id="wait-helpers"></a>

## 待機ヘルパー

これらは 1 回の呼び出しでタスクを作成して待機します。それぞれ最後の引数として省略可能な `cancel: Cancel` を受け取ります。後からタスクを検査する必要がない場合に使用してください。`is_completed()` / `is_canceled()` が必要な場合は、タスクを明示的に作成してください。

### Task.wait_all_v

```gdscript
static func wait_all_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`all_v` を待機します。結果配列を返すか、キャンセルされた場合は `null` を返します。

### Task.wait_all_settled_v

```gdscript
static func wait_all_settled_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`all_settled_v` を待機します。タスクの配列を返すか、キャンセルされた場合は `null` を返します。

### Task.wait_any_v

```gdscript
static func wait_any_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`any_v` を待機します。最初に完了した結果を返すか、キャンセルされた場合は `null` を返します。

### Task.wait_race_v

```gdscript
static func wait_race_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`race_v` を待機します。最初に確定したタスクを返すか、外側の待機がキャンセルされた場合は `null` を返します。

### Task.wait_count_v

```gdscript
static func wait_count_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`count_v` を待機します。完了数を返すか、キャンセルされた場合は `null` を返します。

### Task.wait_index_v

```gdscript
static func wait_index_v(init_array: Array, cancel: Cancel = null) -> Variant
```

`index_v` を待機します。最初に完了したインデックスを返すか、キャンセルされた場合は `null` を返します。

### Task.wait_delay

```gdscript
static func wait_delay(timeout: float, ignore_pause := false, ignore_time_scale := false, cancel: Cancel = null) -> Variant
```

`delay` を待機します。遅延値を返すか、キャンセルされた場合は `null` を返します。

### Task.wait_defer

```gdscript
static func wait_defer(cancel: Cancel = null) -> Variant
```

`defer` を待機します。完了したかキャンセルされたかに関係なく `null` を返します。区別が必要な場合は `Task.defer()` を直接使用してください。

### Task.wait_defer_idle_frame

```gdscript
static func wait_defer_idle_frame(cancel: Cancel = null) -> Variant
```

`defer_idle_frame` を待機します。プロセスデルタを返すか、キャンセルされた場合は `null` を返します。

### Task.wait_defer_idle

```gdscript
static func wait_defer_idle(cancel: Cancel = null) -> Variant
```

`defer_idle` を待機します。プロセスデルタを返すか、キャンセルされた場合は `null` を返します。

### Task.wait_defer_physics_frame

```gdscript
static func wait_defer_physics_frame(cancel: Cancel = null) -> Variant
```

`defer_physics_frame` を待機します。物理デルタを返すか、キャンセルされた場合は `null` を返します。

### Task.wait_defer_physics

```gdscript
static func wait_defer_physics(cancel: Cancel = null) -> Variant
```

`defer_physics` を待機します。物理デルタを返すか、キャンセルされた場合は `null` を返します。

<a id="inspection"></a>

## 状態確認

### Task.wait

```gdscript
func wait(cancel: Cancel = null) -> Variant
```

タスクが確定するまで待機します。結果を返すか、キャンセルされた場合は `null` を返します。

**ユースケース**

* シグナル/メソッドの結果を読み取る。
* コンポジションを結合する。
* タイムアウトまたは外部キャンセルを適用する。

`await` とともに使用する必要があります。タスクがすでに確定している場合は、即座に戻ります。

### Task.is_pending

```gdscript
func is_pending() -> bool
```

完了もキャンセルもされていない間は `true`。

**ユースケース**

* 重複した処理の開始を避ける。
* タスクにまだキャンセルソースが必要かどうかを判断する。
* テストで初期状態をアサートする。

### Task.is_completed

```gdscript
func is_completed() -> bool
```

結果が利用可能な場合は `true`。

**ユースケース**

* 完了した `null` 結果とキャンセルを区別する。
* 待機解除後にタスクを確認する。
* バッチ結果を検証する。

### Task.is_canceled

```gdscript
func is_canceled() -> bool
```

タスクがキャンセルされた場合は `true`。

**ユースケース**

* タイムアウト/失敗を報告する。
* クリーンアップロジックを分岐する。
* テストでキャンセルをアサートする。

### Task.get_state

```gdscript
func get_state() -> int
```

`Task.STATE_*` 定数のいずれかを返します。

**ユースケース**

* ログと診断。
* 2 つの保留状態を区別する。
* 状態をシリアライズするプロトコルコード。

### Task.get_name

```gdscript
func get_name() -> StringName
```

`&"Task.delay"` などのデバッグ名を返します。この名前は一意ではありません。

**ユースケース**

* ログメッセージ。
* デバッガーラベル。
* テストアサーション。
