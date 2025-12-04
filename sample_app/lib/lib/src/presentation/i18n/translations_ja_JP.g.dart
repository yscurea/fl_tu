///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsJaJp = Translations; // ignore: unused_element

class Translations with BaseTranslations<AppLocale, Translations> {
  /// Returns the current translations of the given [context].
  ///
  /// Usage:
  /// final t = Translations.of(context);
  static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  Translations({
    Map<String, Node>? overrides,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
    TranslationMetadata<AppLocale, Translations>? meta,
  }) : assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
       $meta =
           meta ??
           TranslationMetadata(
             locale: AppLocale.jaJp,
             overrides: overrides ?? {},
             cardinalResolver: cardinalResolver,
             ordinalResolver: ordinalResolver,
           );

  /// Metadata for the translations of <ja-JP>.
  @override
  final TranslationMetadata<AppLocale, Translations> $meta;

  late final Translations _root = this; // ignore: unused_field

  Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

  // Translations
  late final TranslationsAuthJaJp auth = TranslationsAuthJaJp.internal(_root);
  late final TranslationsComponentsJaJp components = TranslationsComponentsJaJp.internal(_root);
  late final TranslationsTodoJaJp todo = TranslationsTodoJaJp.internal(_root);
}

// Path: auth
class TranslationsAuthJaJp {
  TranslationsAuthJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final TranslationsAuthSignInJaJp signIn = TranslationsAuthSignInJaJp.internal(_root);
}

// Path: components
class TranslationsComponentsJaJp {
  TranslationsComponentsJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: '確認'
  String get confirm => '確認';

  /// ja-JP: '閉じる'
  String get close => '閉じる';

  /// ja-JP: 'キャンセル'
  String get cancel => 'キャンセル';
}

// Path: todo
class TranslationsTodoJaJp {
  TranslationsTodoJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: '本当に${action}しますか？'
  String confirmMessage({required Object action}) => '本当に${action}しますか？';

  /// ja-JP: 'ログアウト'
  String get signOut => 'ログアウト';

  /// ja-JP: 'キャンセル'
  String get cancel => 'キャンセル';

  /// ja-JP: '削除'
  String get delete => '削除';

  /// ja-JP: '保存'
  String get save => '保存';

  /// ja-JP: '選択'
  String get select => '選択';

  /// ja-JP: 'クリア'
  String get clear => 'クリア';

  /// ja-JP: '再試行'
  String get retry => '再試行';

  /// ja-JP: '未設定'
  String get notSet => '未設定';

  late final TranslationsTodoTodoListJaJp todoList = TranslationsTodoTodoListJaJp.internal(_root);
  late final TranslationsTodoTodoDetailJaJp todoDetail = TranslationsTodoTodoDetailJaJp.internal(_root);
  late final TranslationsTodoTodoEditorJaJp todoEditor = TranslationsTodoTodoEditorJaJp.internal(_root);
  late final TranslationsTodoNavigationJaJp navigation = TranslationsTodoNavigationJaJp.internal(_root);
  late final TranslationsTodoErrorJaJp error = TranslationsTodoErrorJaJp.internal(_root);
}

// Path: auth.signIn
class TranslationsAuthSignInJaJp {
  TranslationsAuthSignInJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'サインイン'
  String get title => 'サインイン';

  /// ja-JP: '再試行'
  String get retry => '再試行';

  late final TranslationsAuthSignInEmailFieldJaJp emailField = TranslationsAuthSignInEmailFieldJaJp.internal(_root);
  late final TranslationsAuthSignInPasswordFieldJaJp passwordField = TranslationsAuthSignInPasswordFieldJaJp.internal(_root);
  late final TranslationsAuthSignInSubmitButtonJaJp submitButton = TranslationsAuthSignInSubmitButtonJaJp.internal(_root);

  /// ja-JP: 'デモ用の固定レスポンスを返す API クライアントを使用しています。'
  String get demoNotice => 'デモ用の固定レスポンスを返す API クライアントを使用しています。';

  late final TranslationsAuthSignInSignedInPanelJaJp signedInPanel = TranslationsAuthSignInSignedInPanelJaJp.internal(_root);
}

// Path: todo.todoList
class TranslationsTodoTodoListJaJp {
  TranslationsTodoTodoListJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'TODO一覧'
  String get title => 'TODO一覧';

  /// ja-JP: 'TODOが登録されていません'
  String get empty => 'TODOが登録されていません';

  /// ja-JP: '期限: ${date}'
  String dueDateLabel({required Object date}) => '期限: ${date}';

  /// ja-JP: 'TODOを追加'
  String get addTitle => 'TODOを追加';

  late final TranslationsTodoTodoListDeleteDialogJaJp deleteDialog = TranslationsTodoTodoListDeleteDialogJaJp.internal(_root);
  late final TranslationsTodoTodoListDeleteErrorJaJp deleteError = TranslationsTodoTodoListDeleteErrorJaJp.internal(_root);
  late final TranslationsTodoTodoListErrorJaJp error = TranslationsTodoTodoListErrorJaJp.internal(_root);
}

// Path: todo.todoDetail
class TranslationsTodoTodoDetailJaJp {
  TranslationsTodoTodoDetailJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'TODO詳細'
  String get title => 'TODO詳細';

  /// ja-JP: 'TODOを編集'
  String get editTitle => 'TODOを編集';

  /// ja-JP: '詳細の取得に失敗しました'
  String get errorLoading => '詳細の取得に失敗しました';

  /// ja-JP: '完了'
  String get completionLabel => '完了';

  /// ja-JP: '期限'
  String get dueDateLabel => '期限';

  /// ja-JP: '作成日時'
  String get createdAtLabel => '作成日時';

  /// ja-JP: '更新日時'
  String get updatedAtLabel => '更新日時';

  /// ja-JP: '詳細の取得に失敗しました: ${cause}'
  String loadFailure({required Object cause}) => '詳細の取得に失敗しました: ${cause}';
}

// Path: todo.todoEditor
class TranslationsTodoTodoEditorJaJp {
  TranslationsTodoTodoEditorJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'タイトル'
  String get titleLabel => 'タイトル';

  /// ja-JP: '例: 買い物に行く'
  String get titleHint => '例: 買い物に行く';

  /// ja-JP: '説明'
  String get descriptionLabel => '説明';

  /// ja-JP: '詳細を入力 (任意)'
  String get descriptionHint => '詳細を入力 (任意)';

  /// ja-JP: '期限: ${date}'
  String dueDateLabel({required Object date}) => '期限: ${date}';
}

// Path: todo.navigation
class TranslationsTodoNavigationJaJp {
  TranslationsTodoNavigationJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'TODO ID が指定されていません'
  String get missingTodoId => 'TODO ID が指定されていません';
}

// Path: todo.error
class TranslationsTodoErrorJaJp {
  TranslationsTodoErrorJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final TranslationsTodoErrorCreateJaJp create = TranslationsTodoErrorCreateJaJp.internal(_root);
}

// Path: auth.signIn.emailField
class TranslationsAuthSignInEmailFieldJaJp {
  TranslationsAuthSignInEmailFieldJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'メールアドレス'
  String get label => 'メールアドレス';

  /// ja-JP: 'メールアドレスを入力してください'
  String get requiredError => 'メールアドレスを入力してください';

  /// ja-JP: '正しいメールアドレスの形式で入力してください'
  String get invalidError => '正しいメールアドレスの形式で入力してください';
}

// Path: auth.signIn.passwordField
class TranslationsAuthSignInPasswordFieldJaJp {
  TranslationsAuthSignInPasswordFieldJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'パスワード'
  String get label => 'パスワード';

  /// ja-JP: 'パスワードを入力してください'
  String get requiredError => 'パスワードを入力してください';

  /// ja-JP: 'パスワードが短すぎます'
  String get tooShortError => 'パスワードが短すぎます';
}

// Path: auth.signIn.submitButton
class TranslationsAuthSignInSubmitButtonJaJp {
  TranslationsAuthSignInSubmitButtonJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'サインイン'
  String get idle => 'サインイン';

  /// ja-JP: 'サインイン中...'
  String get loading => 'サインイン中...';
}

// Path: auth.signIn.signedInPanel
class TranslationsAuthSignInSignedInPanelJaJp {
  TranslationsAuthSignInSignedInPanelJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'サインイン中のアカウント'
  String get heading => 'サインイン中のアカウント';

  /// ja-JP: 'TODO一覧へ'
  String get goToListCta => 'TODO一覧へ';
}

// Path: todo.todoList.deleteDialog
class TranslationsTodoTodoListDeleteDialogJaJp {
  TranslationsTodoTodoListDeleteDialogJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: '削除確認'
  String get title => '削除確認';

  /// ja-JP: 'TODOを削除しますか？'
  String get message => 'TODOを削除しますか？';
}

// Path: todo.todoList.deleteError
class TranslationsTodoTodoListDeleteErrorJaJp {
  TranslationsTodoTodoListDeleteErrorJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: 'TODOの削除中にネットワークエラーが発生しました'
  String get network => 'TODOの削除中にネットワークエラーが発生しました';

  /// ja-JP: '削除対象のTODOが見つかりませんでした'
  String get notFound => '削除対象のTODOが見つかりませんでした';
}

// Path: todo.todoList.error
class TranslationsTodoTodoListErrorJaJp {
  TranslationsTodoTodoListErrorJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: '予期しないエラーが発生しました'
  String get unexpected => '予期しないエラーが発生しました';
}

// Path: todo.error.create
class TranslationsTodoErrorCreateJaJp {
  TranslationsTodoErrorCreateJaJp.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja-JP: '無効な入力: ${details}'
  String invalidInput({required Object details}) => '無効な入力: ${details}';

  /// ja-JP: 'そのTODOは既に存在します'
  String get alreadyExists => 'そのTODOは既に存在します';

  /// ja-JP: 'TODOが見つかりません'
  String get notFound => 'TODOが見つかりません';

  /// ja-JP: 'ネットワークエラーが発生しました'
  String get network => 'ネットワークエラーが発生しました';

  /// ja-JP: '不明なエラーが発生しました'
  String get unknown => '不明なエラーが発生しました';
}
