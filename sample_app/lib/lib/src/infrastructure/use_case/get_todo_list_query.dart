import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../application/dto/output/todo_summary.dart';
import '../../application/use_case/query/todo/fetch_todo_list.dart';
import '../../domain/exception/network_exception.dart';
import '../../domain/repository/todo_repository.dart';
import '../repository/todo_repository.dart';

/// 一覧取得ユースケースの具体実装を提供するプロバイダ。
///
/// ここでアプリケーション層（抽象）とインフラ層（実装）を紐付けます。
final getTodoListQueryProvider = Provider<FetchTodoListQuery>(
  (final ref) =>
      FetchTodoListQueryImpl(repository: ref.watch(todoRepositoryProvider)),
);

/// 一覧を取得するインフラ層実装。
class FetchTodoListQueryImpl implements FetchTodoListQuery {
  FetchTodoListQueryImpl({required final TodoRepository repository})
    : _repository = repository;
  final TodoRepository _repository;

  @override
  Future<Either<FetchTodoListException, List<TodoSummary>>> call({
    final bool? isCompleted,
  }) async {
    try {
      final todos = await _repository.findAll();
      // 不要な情報をプレゼンテーション層に漏らさないようにするため
      // ドメインエンティティ を DTO への変換して返す
      final summaries = todos.map(TodoSummary.fromDomainEntity).toList();
      return Right(summaries);
    } on NetworkException catch (e) {
      return Left(FetchTodoListNetworkException(cause: e));
    }
  }
}
