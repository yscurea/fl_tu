import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/exception/network_exception.dart';
import '../../../../domain/exception/todo.dart' as domain;
import '../../../../domain/repository/todo_repository.dart';
import '../../../../infrastructure/repository/todo_repository.dart';

/// 削除ユースケースをUIへ提供するプロバイダ。
final deleteTodoCommandProvider = Provider(
  (final ref) =>
      DeleteTodoCommand(repository: ref.watch(todoRepositoryProvider)),
);

/// 削除ユースケース。
///
/// - DDDでは状態変更の操作を「コマンド」と捉え、
///   このようなクラスにまとめてテストしやすくします。
class DeleteTodoCommand {
  DeleteTodoCommand({required final TodoRepository repository})
    : _repository = repository;
  final TodoRepository _repository;

  Future<Either<DeleteTodoException, void>> call({
    required final String id,
  }) async {
    /// IDのみで操作できるのは、ユースケース側で必要最低限の情報を要求しているからです。
    try {
      await _repository.delete(id);
      return const Right(null);
    } on domain.NotFoundException {
      return const Left(NotFoundException());
    } on NetworkException catch (e) {
      return Left(DeleteTodoNetworkException(detail: e));
    }
    // 使用するドメインロジックが想定しているException以外はcatchしない
    // それは修正すべきドメイン層のバグとみなしてそのまま上位に伝播させる
  }
}

sealed class DeleteTodoException implements Exception {
  const DeleteTodoException();
}

final class NotFoundException extends DeleteTodoException {
  const NotFoundException();
}

final class DeleteTodoNetworkException extends DeleteTodoException {
  const DeleteTodoNetworkException({required this.detail});
  final NetworkException detail;
}
