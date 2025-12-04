import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/exception/network_exception.dart' as domain;
import '../../../../domain/service/todo_update_service.dart' as domain;
import '../../../../infrastructure/service/todo_update_service.dart';

final updateTodoFieldCommandProvider = Provider.autoDispose(
  (final ref) =>
      UpdateTodoFieldCommand(service: ref.watch(todoUpdateServiceProvider)),
);

/// タイトル・説明・締切といった単項目更新をまとめたユースケース
///
/// UI側はこのプロバイダを通して、必要なフィールドだけを更新
class UpdateTodoFieldCommand {
  UpdateTodoFieldCommand({required final domain.TodoUpdateService service})
    : _service = service;
  final domain.TodoUpdateService _service;

  Future<Either<UpdateTodoException, void>> updateTitle({
    required final String todoId,
    required final String title,
  }) async {
    try {
      await _service.updateTitle(todoId: todoId, title: title);
      return const Right(null);
    } on NotFoundException {
      return const Left(NotFoundException());
    } on domain.NetworkException catch (error) {
      return Left(NetworkException(detail: error));
    }
    // 使用するドメインロジックが想定しているException以外はcatchしない
    // それは修正すべきドメイン層のバグとみなしてそのまま上位に伝播させる
  }

  Future<Either<UpdateTodoException, void>> updateDescription({
    required final String todoId,
    final String? description,
  }) async {
    try {
      await _service.updateDescription(
        todoId: todoId,
        description: description,
      );
      return const Right(null);
    } on NotFoundException {
      return const Left(NotFoundException());
    } on domain.NetworkException catch (error) {
      return Left(NetworkException(detail: error));
    }
  }

  Future<Either<UpdateTodoException, void>> updateDueDate({
    required final String todoId,
    final DateTime? dueDate,
  }) async {
    try {
      await _service.updateDueDate(todoId: todoId, dueDate: dueDate);
      return const Right(null);
    } on NotFoundException {
      return const Left(NotFoundException());
    } on domain.NetworkException catch (error) {
      return Left(NetworkException(detail: error));
    }
  }

  Future<Either<UpdateTodoException, void>> updateCompletion({
    required final String todoId,
    required final bool isCompleted,
  }) async {
    /// 完了状態のみを扱うことで、副作用の範囲を最小化しています。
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

sealed class UpdateTodoException implements Exception {
  const UpdateTodoException();
}

final class NotFoundException extends UpdateTodoException {
  const NotFoundException();
}

final class NetworkException extends UpdateTodoException {
  const NetworkException({required this.detail});
  final domain.NetworkException detail;
}
