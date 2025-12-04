import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/entity/todo.dart';
import '../../domain/exception/todo.dart';
import '../../domain/repository/todo_repository.dart';
import '../mock_data_source.dart';

/// リポジトリ実装をアプリケーション層へ注入するためのプロバイダ。
final todoRepositoryProvider = Provider<TodoRepository>((final ref) {
  return TodoRepositoryImpl();
});

/// [TodoRepository]の実装。
///
/// - ドメイン層の抽象（インターフェース）を満たすことで、
///   アプリケーション層からは保存先を意識させない
/// - ここでは学習目的のため、簡易的にメモリ上のMapを使う
class TodoRepositoryImpl implements TodoRepository {
  @override
  Future<Todo> create(final Todo todo) async {
    await _delay();

    /// 重複チェックはリポジトリが担い、ドメイン例外へ変換します。
    if (todoStorage.containsKey(todo.id)) {
      throw const AlreadyExistsException();
    }
    todoStorage.addAll({todo.id: todo});
    return todo;
  }

  @override
  Future<void> delete(final String id) async {
    await _delay();
    final removed = todoStorage.remove(id);
    if (removed == null) {
      throw const NotFoundException();
    }
  }

  @override
  Future<List<Todo>> findAll() async {
    await _delay();
    final todos = todoStorage.values.toList(growable: false);
    return todos;
  }

  @override
  Future<Todo> findById(final String id) async {
    await _delay();
    final target = todoStorage[id];
    if (target == null) {
      throw const NotFoundException();
    }
    return target;
  }

  @override
  Future<Todo> update(final Todo todo) async {
    await _delay();
    if (!todoStorage.containsKey(todo.id)) {
      throw const NotFoundException();
    }
    todoStorage[todo.id] = todo;
    return todo;
  }

  Future<void> _delay() async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
  }
}
