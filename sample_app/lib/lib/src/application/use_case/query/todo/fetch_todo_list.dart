import 'package:fpdart/fpdart.dart';

import '../../../../domain/exception/network_exception.dart';
import '../../../dto/output/todo_summary.dart';

/// 一覧取得ユースケースの抽象。
///
/// アプリケーション層の「読み取り操作」は、実装が複数あっても差し替えられるよう抽象クラスで表現します。
abstract class FetchTodoListQuery {
  const FetchTodoListQuery();

  /// フィルタ条件を受け取り、`Either`で結果またはエラーを返します。
  Future<Either<FetchTodoListException, List<TodoSummary>>> call();
}

/// 一覧系ユースケースで想定されるエラーの基底クラス。
sealed class FetchTodoListException implements Exception {
  const FetchTodoListException();
}

/// ネットワーク障害時に使用する例外。
final class FetchTodoListNetworkException extends FetchTodoListException {
  const FetchTodoListNetworkException({required this.cause});
  final NetworkException cause;
}
