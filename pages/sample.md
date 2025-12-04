
# TODOサンプルアプリのアーキテクチャ解説

Flutter + Riverpod を使って、

- DDD（ドメイン駆動設計）
- MVVM（Model–View–ViewModel）
- MVC（Model–View–Controller）

の考え方を組み合わせたサンプルアプリです。

この README は「**アーキテクチャ初心者向けの設計資料**」として、

- どのフォルダに何を書けばよいか
- DDD / MVVM / MVC がこのプロジェクトでどう対応しているか
- Flutter Riverpod で Controller / ViewModel / Model をどう分けているか

を丁寧に説明することを目的にしています。

---

## 全体像：このプロジェクトのレイヤ構造

まずはざっくり、上から下へ「どんな役割のコードが並んでいるか」をイメージします。

```text
┌────────────────────────────────────────┐
│ presentation 層（UI / Controller / ViewModel）│
│  - Flutter Widget（View / MVCのView）       │
│  - Riverpod Controller（MVCのController）   │
│  - Riverpod Notifier（MVVMのViewModel）     │
└───────────────↓────────────────────────┘
┌────────────────────────────────────────┐
│ application 層（ユースケース）              │
│  - コマンド / クエリ（アプリの操作の単位）  │
└───────────────↓────────────────────────┘
┌────────────────────────────────────────┐
│ domain 層（DDDのドメインモデル）          │
│  - エンティティ / 値オブジェクト / サービス │
└───────────────↑────────────────────────┘
┌────────────────────────────────────────┐
│ infrastructure 層（実際のAPI / DBなど）     │
│  - APIクライアント / リポジトリ実装        │
└────────────────────────────────────────┘
```

簡単に言うと、

- **DDD**: `domain` 層でビジネスルールを表現する
- **MVVM**: `Notifier` で ViewModel をつくり、`Widget` から監視する
- **MVC**: `Controller` で「画面の操作フロー」をまとめる

という形になっています。

依存関係は次のルールを守ります。

- `presentation -> application -> domain` と **一方向** に進む
- `infrastructure` は `application` / `domain` に依存してよいが、その逆はNG
- 循環参照（お互いに importし合う）は禁止

---

## 各フォルダと DDD / MVVM / MVC の対応

### `lib/src/domain`（DDD: ドメインモデル）

**「アプリのビジネスルールそのもの」** を担当する層です。

- エンティティ（`entity/`）
- 値オブジェクト（`value_object/`）
- ドメインサービス（`service/`）
- リポジトリのインターフェース（`repository/`）

などを配置します。

ここは DDD でいう「ドメインモデル」にあたり、UIやHTTPのことは知りません。

例: TODOエンティティ（`lib/src/domain/entity/todo.dart`）

```dart
class Todo {
	Todo._({
		required this.id,
		required String title,
		required DateTime createdAt,
		bool isCompleted = false,
		String? description,
		DateTime? dueDate,
		DateTime? updatedAt,
	}) : _title = title,
			 _description = description,
			 _dueDate = dueDate,
			 _isCompleted = isCompleted,
			 _createdAt = createdAt,
			 _updatedAt = updatedAt ?? createdAt;

	factory Todo.create({
		required String title,
		required String? description,
		required DateTime? dueDate,
	}) {
		final id = const Uuid().v4();
		final now = DateTime.now();
		return Todo._(
			id: id,
			createdAt: now,
			title: title,
			description: description,
			dueDate: dueDate,
		);
	}

	// タイトルや説明を更新すると、自動的に updatedAt も更新される
	set title(String value) {
		_title = value;
		_updatedAt = DateTime.now();
	}

	void toggleCompletion() {
		_isCompleted = !isCompleted;
		_updatedAt = DateTime.now();
	}
}
```

**ポイント**

- 「TODO とは何か？」というビジネス上のルールをこのクラスに閉じ込めます。
- UI からこのクラスを直接いじるのではなく、アプリケーション層経由で操作します。

---

### `lib/src/application`（ユースケース層 = DDDアプリケーションサービス）

ここは「**アプリとして何ができるか**」を表す層です。

- `use_case/command/...` : 何かを変更する操作（作成・更新・削除 など）
- `use_case/query/...` : データを取得する操作（一覧取得、詳細取得 など）
- DTO（`dto/input`, `dto/output`）: 画面や外部とのデータ受け渡しの形

例: TODO完了状態の更新ユースケース（`lib/src/application/use_case/command/todo/update_todo_field.dart`）

```dart
final updateTodoFieldCommandProvider = Provider.autoDispose(
	(ref) =>
			UpdateTodoFieldCommand(service: ref.watch(todoUpdateServiceProvider)),
);

class UpdateTodoFieldCommand {
	UpdateTodoFieldCommand({required domain.TodoUpdateService service})
		: _service = service;

	final domain.TodoUpdateService _service;

	Future<Either<UpdateTodoException, void>> updateCompletion({
		required String todoId,
		required bool isCompleted,
	}) async {
		try {
			await _service.updateCompletion(todoId: todoId, isCompleted: isCompleted);
			return const Right(null);
		} on NotFoundException {
			return const Left(NotFoundException());
		} on domain.NetworkException catch (error) {
			return Left(NetworkException(detail: error));
		}
	}
}
```

**ポイント**

- 「どのドメインサービスをどう組み合わせるか」「どのエラーを上に返すか」を決める場所です。
- ここは DDD の「アプリケーションサービス」に相当し、**1メソッド = 1ユースケース** を意識します。

---

### `lib/src/infrastructure`（インフラ層 = 実際のI/O）

ここには「**外の世界とのやりとり**」を書きます。

- APIクライアント（`api/`）
- リポジトリの実装（`repository/`）
- 実際のドメインサービスの具象実装（`service/`）

アプリケーション層やドメイン層が定義したインターフェースを、ここで具体的な HTTP 通信やデータ変換で埋めています。

---

### `lib/src/presentation`（UI層 = MVCのView + Controller / MVVMのView + ViewModel）

ここが Flutter 特有の部分で、**MVC と MVVM を Riverpod で実現** している層です。

- `widget/` : Flutter の画面・部品（View）
- `controller/` : ユーザー操作のフロー（MVC の Controller）
- `notifier/` + `state/` : 画面状態（MVVM の ViewModel）
- `i18n/` : 文言管理
- `navigation/` : ルーティング

次のセクションで詳しく見ていきます。

---

## Riverpodで実現する MVC + MVVM

このアプリでは、プレゼンテーション層をさらに 3 つの役割に分けています。

1. **View（Widget）**: 画面の見た目と、どの操作が起きたかを Controller に伝える
2. **Controller（Notifier<void>）**: 操作フロー（バリデーション、ユースケース実行、画面遷移など）をまとめる
3. **ViewModel（Notifier / AsyncNotifier）**: 画面に表示する状態（リスト、フォーム値、ローディング状態など）を管理する

### 1. View: 画面（Widget）がやること

`lib/src/presentation/widget/...` 配下のクラスがここにあたります。

- 見た目（レイアウト・色・アイコンなど）を定義する
- ボタンが押された、テキストが入力された、などのイベントを **Controller に伝えるだけ** にする
- ビジネスロジック（「このときに保存してよいか？」など）は書かない

例: TODO一覧画面（`lib/src/presentation/widget/todo/list/todo_list.dart`）の一部

```dart
class TodoListWidget extends ConsumerWidget {
	const TodoListWidget({super.key});

	@override
	Widget build(BuildContext context, WidgetRef ref) {
		return Scaffold(
			appBar: AppBar(
				title: Text(context.t.todo.todoList.title),
				actions: [
					IconButton(
						onPressed: ref.read(todoListController.notifier).refresh,
						icon: const Icon(Icons.refresh),
					),
				],
			),
			body: const _TodoListBody(),
		);
	}
}
```

`onPressed:` から見てわかるように、Widget は「ボタン押されたよ！ Controller さんお願い！」と呼び出しているだけです。

### 2. Controller: MVCのControllerに相当

`lib/src/presentation/controller/...` 配下のクラスがここにあたります。

このプロジェクトでは、Controller は次の3ステップだけを担当します。

1. ユーザー操作を受け取る（ボタンが押された 等）
2. アプリケーション層のユースケースを呼び出す
3. 必要に応じて Notifier に「こういう状態にして」と指示する

### Controller (操作のオーケストレーター)

例: `lib/src/presentation/controller/auth/sign_in_controller.dart`

```dart
final signInControllerProvider =
		NotifierProvider.autoDispose<SignInController, void>(SignInController.new);

class SignInController extends Notifier<void> {
	@override
	void build() {}

	Future<void> submit({
		required BuildContext context,
		required GlobalKey<FormState> formKey,
	}) async {
		final notifier = ref.read(signInFormProvider.notifier);
		final formState = ref.read(signInFormProvider);
		if (formState.isSubmitting) return;

		final state = formKey.currentState;
		if (state == null || !state.validate()) return;

		FocusScope.of(context).unfocus();
		notifier.setSubmitting(true);

		final credentials = SignInCredentials(
			email: formState.email.trim(),
			password: formState.password,
		);

		try {
			await ref.read(signInUserCommandProvider).call(credentials);
			// 成功時のSnackBar表示や画面遷移はControllerが担当
			if (context.mounted) context.go('/list');
		} finally {
			if (ref.mounted) notifier.setSubmitting(false);
		}
	}
}
```

**ポイント（何をどこに書くかのイメージ）**

- `submit` は UI からの「ログインボタン押下」を受け取り、フォームの検証・フォーカス解除・ローディング制御・画面遷移など、**画面よりの処理だけ** を担当します。
- 「どうやってサインインするか」（メールアドレスとパスワードで認証して…等）の詳しいルールや永続化は、アプリケーション層の `signInUserCommandProvider` に任せます。
- Controllerは「成功したらどの画面へ行くか」「失敗したら何を見せるか」といった **結果の見せ方** だけを決めます。

TODO一覧でも同様に、`lib/src/presentation/controller/todo/todo_list_controller.dart` が完了トグルや削除フローをまとめています。

```dart
final todoListController = NotifierProvider<TodoListController, void>(
	TodoListController.new,
);

class TodoListController extends Notifier<void> {
	@override
	void build() {}

	Future<void> toggleCompletion({required String todoId}) async {
		// 楽観的更新: 画面を先に更新してからユースケースを呼ぶ
		final currentTodo = ref
				.read(todoListAsyncProvider)
				.value
				.firstWhereOrNull((todo) => todo.id == todoId);
		final oldCompletion = currentTodo?.isCompleted;
		if (oldCompletion == null) return;

		ref.read(todoListAsyncProvider.notifier).updateTodoSummary(
					todoId: todoId,
					updatedTodo: (todo) => todo.copyWith(isCompleted: !oldCompletion),
				);

		final result = await ref
				.read(updateTodoFieldCommandProvider)
				.updateCompletion(todoId: todoId, isCompleted: !oldCompletion);

		// 失敗時はNotifierにロールバックを指示
		result.match((_) {
			ref.read(todoListAsyncProvider.notifier).updateTodoSummary(
						todoId: todoId,
						updatedTodo: (todo) => todo.copyWith(isCompleted: oldCompletion),
					);
		}, (_) => null);
	}

	void refresh() {
		ref.invalidate(todoListAsyncProvider, asReload: true);
	}
}
```

### 3. ViewModel: MVVMのViewModelに相当（State Notifier）

`lib/src/presentation/notifier` ＋ `lib/src/presentation/state` がここにあたります。

状態そのものは `AsyncNotifier` や `Notifier<State>` で表現し、

- いまの入力値
- ローディング中かどうか
- API呼び出し結果のリスト

といった **画面に必要な情報だけ** を持ちます。Controllerは `state` を直接書き換えず、必ず「メソッド呼び出し」を通じて操作します。

例: `lib/src/presentation/notifier/auth/sign_in_form_provider.dart`

```dart
final signInFormProvider =
		NotifierProvider.autoDispose<SignInFormNotifier, SignInFormState>(
			SignInFormNotifier.new,
		);

class SignInFormNotifier extends Notifier<SignInFormState> {
	@override
	SignInFormState build() => SignInFormState.initial();

	void updateEmail(String email) => state = state.copyWith(email: email);
	void updatePassword(String password) =>
			state = state.copyWith(password: password);
	void togglePasswordVisibility() =>
			state = state.copyWith(obscurePassword: !state.obscurePassword);
	void setSubmitting(bool isSubmitting) =>
			state = state.copyWith(isSubmitting: isSubmitting);
}
```

TODO一覧の非同期状態は `lib/src/presentation/notifier/todo/list/todo_list_async_provider.dart` で管理しています。

```dart
final todoListAsyncProvider =
		AsyncNotifierProvider.autoDispose<TodoListNotifier, List<TodoSummary>>(
			TodoListNotifier.new,
		);

class TodoListNotifier extends AsyncNotifier<List<TodoSummary>> {
	@override
	Future<List<TodoSummary>> build() async {
		final result = await ref.read(getTodoListQueryProvider).call();
		return result.match(
			(failure) => throw failure,
			(todos) => todos,
		);
	}

	void addTodoSummary(TodoSummary todo) {
		state = state.whenData((data) => [...data, todo]);
	}

	void updateTodoSummary({
		required String todoId,
		required TodoSummary Function(TodoSummary) updatedTodo,
	}) {
		state = state.whenData(
			(data) => data
					.map((todo) => todo.id == todoId ? updatedTodo(todo) : todo)
					.toList(),
		);
	}
}
```

**ポイント**

- Notifierは「画面で必要な形に整えられたDTO (`TodoSummary` など)」だけを扱い、`Todo` などのドメインエンティティ自体はアプリケーション層でDTOに変換した後は触りません。
- 通信や例外処理はアプリケーション層のユースケースが担当し、Notifierは「成功したらリストにどう反映するか」など、`state` をどう変えるかだけに集中します。

---

## DDD とプレゼンテーション層のつながり

ドメイン層 (`lib/src/domain`) ではビジネスルールをエンティティ/値オブジェクト/サービスとして表現します。TODOエンティティの例:

```dart
class Todo {
	Todo._({
		required this.id,
		required String title,
		required DateTime createdAt,
		bool isCompleted = false,
		String? description,
		DateTime? dueDate,
		DateTime? updatedAt,
	}) : _title = title,
			 _description = description,
			 _dueDate = dueDate,
			 _isCompleted = isCompleted,
			 _createdAt = createdAt,
			 _updatedAt = updatedAt ?? createdAt;

	factory Todo.create({
		required String title,
		required String? description,
		required DateTime? dueDate,
	}) {
		final id = const Uuid().v4();
		final now = DateTime.now();
		return Todo._(
			id: id,
			createdAt: now,
			title: title,
			description: description,
			dueDate: dueDate,
		);
	}

	// タイトルや説明を更新すると、自動的にupdatedAtも更新される
	set title(String value) {
		_title = value;
		_updatedAt = DateTime.now();
	}

	void toggleCompletion() {
		_isCompleted = !isCompleted;
		_updatedAt = DateTime.now();
	}
}
```

アプリケーション層 (`lib/src/application/use_case`) では、ドメインサービスやリポジトリを組み合わせて「1ユースケース」をまとめます。例えば完了状態の更新:

```dart
final updateTodoFieldCommandProvider = Provider.autoDispose(
	(ref) =>
			UpdateTodoFieldCommand(service: ref.watch(todoUpdateServiceProvider)),
);

class UpdateTodoFieldCommand {
	UpdateTodoFieldCommand({required domain.TodoUpdateService service})
		: _service = service;
	final domain.TodoUpdateService _service;
	Future<Either<UpdateTodoException, void>> updateCompletion({
		required String todoId,
		required bool isCompleted,
	}) async {
		try {
			await _service.updateCompletion(todoId: todoId, isCompleted: isCompleted);
			return const Right(null);
		} on NotFoundException {
			return const Left(NotFoundException());
		} on domain.NetworkException catch (error) {
			return Left(NetworkException(detail: error));
		}
	}
}
```

ここでは「どのドメインサービスを呼ぶか」「どの例外をUI層に伝えるか」を決め、プレゼンテーション層は `Either` の結果を見てトースト表示やリトライのみを担当します。

### レイヤードアーキテクチャとの接続パターン

このTODOアプリでは、典型的なフローは以下のようになります。

1. Widget (`lib/src/presentation/widget/...`) がユーザー操作を受け取り、Controllerを呼び出す。
	 - 例: `TodoListWidget` から `ref.read(todoListController.notifier).toggleCompletion(todoId: todo.id)` を実行。
2. Controller (`lib/src/presentation/controller/...`) がアプリケーション層のユースケースを実行し、必要に応じてNotifierへ指示する。
	 - 例: 完了トグル時の楽観的更新→失敗時ロールバック。
3. Notifier (`lib/src/presentation/notifier/...`) がDTOリストを更新し、UIは `ref.watch(...)` によって自動的に再描画される。
4. アプリケーション層 (`lib/src/application/use_case/...`) はドメインサービス・リポジトリを呼び出し、ドメイン層 (`lib/src/domain/...`) のビジネスルールを実行する。
5. インフラ層 (`lib/src/infrastructure/...`) はHTTPクライアントやMockを実装し、アプリケーション層のインターフェースを満たす。

新しい機能を追加する際は、次の順序で設計・実装することを推奨します。

1. **ドメイン層**: 新しい概念やルールが必要なら、エンティティ/値オブジェクト/サービスを追加する。
2. **アプリケーション層**: その操作を1ユースケースとして `command` / `query` に切り出し、入力DTO/出力DTOを定義する。
3. **インフラ層**: ユースケースが依存するリポジトリやAPIクライアントを実装/拡張する。
4. **プレゼンテーション層**: 
	 - Notifierで画面状態をモデル化（フォーム値、Async状態など）。
	 - Controllerで操作フロー（バリデーション、ダイアログ、ナビゲーション）を組み立てる。
	 - WidgetでController/Notifierを `ref.watch` / `ref.read` してバインドする。

このパターンに従うことで、レイヤードアーキテクチャとRiverpodがうまく噛み合い、UI変更やAPI変更があっても局所的な修正で済む構造になります。