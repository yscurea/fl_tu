import '../entity/signed_in_user.dart';

/// 現在サインインしているユーザーを永続化するためのリポジトリ。
///
/// 単一セッションだけでなく、複数ウィンドウ／プロファイルを同時に扱えるよう
/// セッションIDをキーに管理できるインターフェースを提供します。
abstract class SignedInUserRepository {
  static const defaultSessionId = 'default';

  Future<SignedInUser?> fetch({final String sessionId = defaultSessionId});
  Stream<SignedInUser?> watch({final String sessionId = defaultSessionId});
  Future<void> save(
    final SignedInUser user, {
    final String sessionId = defaultSessionId,
  });
  Future<void> clear({final String sessionId = defaultSessionId});

  /// すべてのセッションIDとユーザーのスナップショットを取得したい場合に使用。
  Future<Map<String, SignedInUser?>> snapshot();

  /// セッション全体の変化を購読したい場合に使用。
  Stream<Map<String, SignedInUser?>> watchAll();
}
