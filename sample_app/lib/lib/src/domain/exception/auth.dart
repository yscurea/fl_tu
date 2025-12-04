/// サインインしていない状態で、サインイン済みユーザーを前提とする
/// 操作を実行しようとした際に投げる例外。
class NotSignedInException implements Exception {
  const NotSignedInException();
}
