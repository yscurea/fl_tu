import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/exception/network_exception.dart' as domain;
import '../../../../domain/repository/todo_repository.dart';
import '../../../../infrastructure/repository/todo_repository.dart';
import '../../../dto/output/todo_detail.dart';

/// 詳細取得ユースケースを公開するプロバイダ。
final getTodoDetailQueryProvider = Provider(
  (final ref) =>
      FetchTodoDetailQuery(queryRepository: ref.watch(todoRepositoryProvider)),
);

/// 読み取り専用のクエリユースケース。
///
/// - DDDでは「状態を読む操作」と「状態を変える操作」を明確に分離する考え方（CQRS）がよく使われます。
/// - このクラスは「読む」側の例として用意しています。
class FetchTodoDetailQuery {
  const FetchTodoDetailQuery({required final TodoRepository queryRepository})
    : _repository = queryRepository;
  final TodoRepository _repository;

  Future<Either<FetchTodoDetailException, TodoDetail>> call({
    required final String id,
  }) async {
    if (id.isEmpty) {
      return const Left(NotFoundException());
    }
    try {
      final todo = await _repository.findById(id);
      return Right(TodoDetail.fromEntity(todo));
    } on domain.NetworkException catch (e) {
      return Left(NetworkException(cause: e));
    } on NotFoundException {
      return const Left(NotFoundException());
    }
  }
}

sealed class FetchTodoDetailException implements Exception {
  const FetchTodoDetailException();
}

final class NotFoundException extends FetchTodoDetailException {
  const NotFoundException();
}

final class NetworkException extends FetchTodoDetailException {
  const NetworkException({required this.cause});
  final domain.NetworkException cause;
}
