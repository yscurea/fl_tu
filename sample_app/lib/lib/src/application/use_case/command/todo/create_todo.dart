import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/entity/todo.dart';
import '../../../../domain/exception/network_exception.dart';
import '../../../../domain/exception/todo.dart' as domain;
import '../../../../domain/repository/todo_repository.dart';
import '../../../../infrastructure/repository/todo_repository.dart';
import '../../../dto/input/todo/new_todo.dart';
import '../../../dto/output/todo_detail.dart';

/// Riverpod経由でユースケース（コマンド）を提供するプロバイダ。
/// UI層はこのプロバイダを介してアプリケーション層のロジックを呼び出します。
final createTodoCommandProvider = Provider(
  (final ref) =>
      CreateTodoCommand(repository: ref.watch(todoRepositoryProvider)),
);

/// 作成ユースケース。
///
/// - アプリケーション層は「ユーザーの操作」を受けて、
///   ドメイン層とインフラ層を協調させる制御ロジックを担います。
/// - ここでは`Either`を返し、失敗パターンも値として扱うことでテストしやすくしています。
class CreateTodoCommand {
  CreateTodoCommand({required final TodoRepository repository})
    : _commandRepository = repository;
  final TodoRepository _commandRepository;

  /// 受け取るDTOでドメインロジックを実行する
  /// というDDDの典型的な流れを体験できるようになっています。
  Future<Either<CreateTodoException, TodoDetail>> call({
    required final NewTodo newTodo,
  }) async {
    final todo = Todo.create(
      title: newTodo.title,
      description: newTodo.description,
      dueDate: newTodo.dueDate,
    );
    try {
      final created = await _commandRepository.create(todo);
      return Right(TodoDetail.fromEntity(created));
    } on NetworkException catch (e) {
      return switch (e) {
        InternalServerErrorException() => const Left(
          CreateTodoNetworkException(),
        ),
        NetworkTimeoutException() => const Left(CreateTodoNetworkException()),
        NetworkUnavailableException() => const Left(
          CreateTodoNetworkException(),
        ),
      };
    } on domain.AlreadyExistsException {
      return const Left(CreateTodoUnknownException());
    }
    // 使用するドメインロジックが想定しているException以外はcatchしない
    // それは修正すべきドメイン層のバグとみなしてそのまま上位に伝播させる
  }
}

sealed class CreateTodoException implements Exception {
  const CreateTodoException();
}

final class CreateTodoInvalidInputException extends CreateTodoException {
  const CreateTodoInvalidInputException();
}

final class CreateTodoAlreadyExistsException extends CreateTodoException {
  const CreateTodoAlreadyExistsException();
}

final class CreateTodoNetworkException extends CreateTodoException {
  const CreateTodoNetworkException();
}

final class CreateTodoUnknownException extends CreateTodoException {
  const CreateTodoUnknownException();
}
