import '../value_object/auth_credentials.dart';

/// サインイン済みユーザーを表すドメインエンティティ。
///
/// IDで一意に識別され、認証情報の更新など状態遷移を自身で担います。
class SignedInUser {
  SignedInUser({
    required this.id,
    required this.email,
    required final AuthCredentials credentials,
    this.displayName,
  }) : _credentials = credentials;

  final String id;
  final String email;
  final String? displayName;
  AuthCredentials _credentials;

  AuthCredentials get credentials => _credentials;

  bool get hasValidAccessToken => !_credentials.isExpired;

  /// リフレッシュ後のトークンを受け取った際に使用するメソッド。
  void updateCredentials(final AuthCredentials next) {
    _credentials = next;
  }
}
