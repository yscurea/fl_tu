///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsEnUs extends Translations with BaseTranslations<AppLocale, Translations> {
  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  TranslationsEnUs({
    Map<String, Node>? overrides,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
    TranslationMetadata<AppLocale, Translations>? meta,
  }) : assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
       $meta =
           meta ??
           TranslationMetadata(
             locale: AppLocale.enUs,
             overrides: overrides ?? {},
             cardinalResolver: cardinalResolver,
             ordinalResolver: ordinalResolver,
           ),
       super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver);

  /// Metadata for the translations of <en-US>.
  @override
  final TranslationMetadata<AppLocale, Translations> $meta;

  late final TranslationsEnUs _root = this; // ignore: unused_field

  @override
  TranslationsEnUs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEnUs(meta: meta ?? this.$meta);

  // Translations
  @override
  late final _TranslationsAuthEnUs auth = _TranslationsAuthEnUs._(_root);
  @override
  late final _TranslationsComponentsEnUs components = _TranslationsComponentsEnUs._(_root);
  @override
  late final _TranslationsTodoEnUs todo = _TranslationsTodoEnUs._(_root);
}

// Path: auth
class _TranslationsAuthEnUs extends TranslationsAuthJaJp {
  _TranslationsAuthEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  late final _TranslationsAuthSignInEnUs signIn = _TranslationsAuthSignInEnUs._(_root);
}

// Path: components
class _TranslationsComponentsEnUs extends TranslationsComponentsJaJp {
  _TranslationsComponentsEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get confirm => 'Confirm';
  @override
  String get close => 'Close';
  @override
  String get cancel => 'Cancel';
}

// Path: todo
class _TranslationsTodoEnUs extends TranslationsTodoJaJp {
  _TranslationsTodoEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String confirmMessage({required Object action}) => 'Are you sure you want to ${action}?';
  @override
  String get signOut => 'Sign Out';
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get save => 'Save';
  @override
  String get select => 'Select';
  @override
  String get clear => 'Clear';
  @override
  String get retry => 'Retry';
  @override
  String get notSet => 'Not set';
  @override
  late final _TranslationsTodoTodoListEnUs todoList = _TranslationsTodoTodoListEnUs._(_root);
  @override
  late final _TranslationsTodoTodoDetailEnUs todoDetail = _TranslationsTodoTodoDetailEnUs._(_root);
  @override
  late final _TranslationsTodoTodoEditorEnUs todoEditor = _TranslationsTodoTodoEditorEnUs._(_root);
  @override
  late final _TranslationsTodoNavigationEnUs navigation = _TranslationsTodoNavigationEnUs._(_root);
  @override
  late final _TranslationsTodoErrorEnUs error = _TranslationsTodoErrorEnUs._(_root);
}

// Path: auth.signIn
class _TranslationsAuthSignInEnUs extends TranslationsAuthSignInJaJp {
  _TranslationsAuthSignInEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get title => 'Sign in';
  @override
  String get retry => 'Retry';
  @override
  late final _TranslationsAuthSignInEmailFieldEnUs emailField = _TranslationsAuthSignInEmailFieldEnUs._(_root);
  @override
  late final _TranslationsAuthSignInPasswordFieldEnUs passwordField = _TranslationsAuthSignInPasswordFieldEnUs._(_root);
  @override
  late final _TranslationsAuthSignInSubmitButtonEnUs submitButton = _TranslationsAuthSignInSubmitButtonEnUs._(_root);
  @override
  String get demoNotice => 'This demo uses a mock API client that always returns the same response.';
  @override
  late final _TranslationsAuthSignInSignedInPanelEnUs signedInPanel = _TranslationsAuthSignInSignedInPanelEnUs._(_root);
}

// Path: todo.todoList
class _TranslationsTodoTodoListEnUs extends TranslationsTodoTodoListJaJp {
  _TranslationsTodoTodoListEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get title => 'TODO List';
  @override
  String get empty => 'No TODOs yet';
  @override
  String dueDateLabel({required Object date}) => 'Due: ${date}';
  @override
  String get addTitle => 'Add TODO';
  @override
  late final _TranslationsTodoTodoListDeleteDialogEnUs deleteDialog = _TranslationsTodoTodoListDeleteDialogEnUs._(_root);
  @override
  late final _TranslationsTodoTodoListDeleteErrorEnUs deleteError = _TranslationsTodoTodoListDeleteErrorEnUs._(_root);
  @override
  late final _TranslationsTodoTodoListErrorEnUs error = _TranslationsTodoTodoListErrorEnUs._(_root);
}

// Path: todo.todoDetail
class _TranslationsTodoTodoDetailEnUs extends TranslationsTodoTodoDetailJaJp {
  _TranslationsTodoTodoDetailEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get title => 'TODO Details';
  @override
  String get editTitle => 'Edit TODO';
  @override
  String get errorLoading => 'Failed to load details';
  @override
  String get completionLabel => 'Completed';
  @override
  String get dueDateLabel => 'Due Date';
  @override
  String get createdAtLabel => 'Created At';
  @override
  String get updatedAtLabel => 'Updated At';
  @override
  String loadFailure({required Object cause}) => 'Failed to load details: ${cause}';
}

// Path: todo.todoEditor
class _TranslationsTodoTodoEditorEnUs extends TranslationsTodoTodoEditorJaJp {
  _TranslationsTodoTodoEditorEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get titleLabel => 'Title';
  @override
  String get titleHint => 'e.g. Go shopping';
  @override
  String get descriptionLabel => 'Description';
  @override
  String get descriptionHint => 'Enter details (optional)';
  @override
  String dueDateLabel({required Object date}) => 'Due: ${date}';
}

// Path: todo.navigation
class _TranslationsTodoNavigationEnUs extends TranslationsTodoNavigationJaJp {
  _TranslationsTodoNavigationEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get missingTodoId => 'TODO ID is not provided';
}

// Path: todo.error
class _TranslationsTodoErrorEnUs extends TranslationsTodoErrorJaJp {
  _TranslationsTodoErrorEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  late final _TranslationsTodoErrorCreateEnUs create = _TranslationsTodoErrorCreateEnUs._(_root);
}

// Path: auth.signIn.emailField
class _TranslationsAuthSignInEmailFieldEnUs extends TranslationsAuthSignInEmailFieldJaJp {
  _TranslationsAuthSignInEmailFieldEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get label => 'Email';
  @override
  String get requiredError => 'Enter your email';
  @override
  String get invalidError => 'Invalid email address';
}

// Path: auth.signIn.passwordField
class _TranslationsAuthSignInPasswordFieldEnUs extends TranslationsAuthSignInPasswordFieldJaJp {
  _TranslationsAuthSignInPasswordFieldEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get label => 'Password';
  @override
  String get requiredError => 'Enter your password';
  @override
  String get tooShortError => 'Password is too short';
}

// Path: auth.signIn.submitButton
class _TranslationsAuthSignInSubmitButtonEnUs extends TranslationsAuthSignInSubmitButtonJaJp {
  _TranslationsAuthSignInSubmitButtonEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get idle => 'Sign in';
  @override
  String get loading => 'Signing in...';
}

// Path: auth.signIn.signedInPanel
class _TranslationsAuthSignInSignedInPanelEnUs extends TranslationsAuthSignInSignedInPanelJaJp {
  _TranslationsAuthSignInSignedInPanelEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get heading => 'Signed in as';
  @override
  String get goToListCta => 'Go to todo list';
}

// Path: todo.todoList.deleteDialog
class _TranslationsTodoTodoListDeleteDialogEnUs extends TranslationsTodoTodoListDeleteDialogJaJp {
  _TranslationsTodoTodoListDeleteDialogEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get title => 'Delete Confirmation';
  @override
  String get message => 'Do you want to delete this TODO?';
}

// Path: todo.todoList.deleteError
class _TranslationsTodoTodoListDeleteErrorEnUs extends TranslationsTodoTodoListDeleteErrorJaJp {
  _TranslationsTodoTodoListDeleteErrorEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get network => 'A network error occurred while deleting the TODO';
  @override
  String get notFound => 'The TODO to be deleted was not found';
}

// Path: todo.todoList.error
class _TranslationsTodoTodoListErrorEnUs extends TranslationsTodoTodoListErrorJaJp {
  _TranslationsTodoTodoListErrorEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String get unexpected => 'An unexpected error occurred';
}

// Path: todo.error.create
class _TranslationsTodoErrorCreateEnUs extends TranslationsTodoErrorCreateJaJp {
  _TranslationsTodoErrorCreateEnUs._(TranslationsEnUs root) : this._root = root, super.internal(root);

  final TranslationsEnUs _root; // ignore: unused_field

  // Translations
  @override
  String invalidInput({required Object details}) => 'Invalid input: ${details}';
  @override
  String get alreadyExists => 'The TODO already exists';
  @override
  String get notFound => 'The TODO was not found';
  @override
  String get network => 'A network error occurred';
  @override
  String get unknown => 'An unknown error occurred';
}
