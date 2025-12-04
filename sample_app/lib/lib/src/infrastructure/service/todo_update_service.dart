import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/entity/todo.dart';
import '../../domain/repository/todo_repository.dart';
import '../../domain/service/todo_update_service.dart';
import '../repository/todo_repository.dart';

/// ドメインサービス実装をDIするプロバイダ
final todoUpdateServiceProvider = Provider.autoDispose<TodoUpdateService>(
  (final ref) =>
      TodoUpdateServiceImpl(repository: ref.watch(todoRepositoryProvider)),
);

/// ドメインサービスのインフラ側実装
///
/// DBに更新する命令を投げるのが本来の実装
/// ここではメモリに保持されたエンティティの状態を更新するために
/// repositoryに処理をお願いしている
class TodoUpdateServiceImpl implements TodoUpdateService {
  TodoUpdateServiceImpl({required final TodoRepository repository})
    : _repository = repository;
  final TodoRepository _repository;

  @override
  Future<void> updateTitle({
    required final String todoId,
    required final String title,
  }) async {
    // 現在のエンティティを取得
    final todo = await _fetch(todoId);
    // エンティティに振る舞いを委譲
    todo.title = title;
    // 永続化
    await _repository.update(todo);
  }

  @override
  Future<void> updateDescription({
    required final String todoId,
    final String? description,
  }) async {
    final todo = await _fetch(todoId);
    todo.description = description;
    await _repository.update(todo);
  }

  @override
  Future<void> updateDueDate({
    required final String todoId,
    final DateTime? dueDate,
  }) async {
    final todo = await _fetch(todoId);
    todo.dueDate = dueDate;
    await _repository.update(todo);
  }

  @override
  Future<void> updateCompletion({
    required final String todoId,
    required final bool isCompleted,
  }) async {
    /// ドメインエンティティの`toggleCompletion`を使い、
    /// 状態遷移の責務をエンティティ自身に残します。
    final todo = await _fetch(todoId);
    if (todo.isCompleted != isCompleted) {
      todo.toggleCompletion();
      await _repository.update(todo);
    }
  }

  Future<Todo> _fetch(final String todoId) async {
    await _delay();

    /// 共有処理をプライベートメソッド化するのも、
    /// ユースケースを読みやすくするためのテクニックです。
    return _repository.findById(todoId);
  }

  Future<void> _delay() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
