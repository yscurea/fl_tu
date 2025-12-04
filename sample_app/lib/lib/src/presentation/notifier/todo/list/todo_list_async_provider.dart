import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../application/dto/output/todo_summary.dart';
import '../../../../infrastructure/use_case/get_todo_list_query.dart';

/// Summary一覧を管理
///
/// - プレゼンテーション層からアプリケーション層のクエリ/コマンドを呼び出す橋渡し
/// - AsyncNotifierにより読み込み中・成功・失敗の状態をシンプルに扱えます。
final todoListAsyncProvider =
    AsyncNotifierProvider.autoDispose<TodoListNotifier, List<TodoSummary>>(
      TodoListNotifier.new,
    );

class TodoListNotifier extends AsyncNotifier<List<TodoSummary>> {
  @override
  Future<List<TodoSummary>> build() async {
    /// 初期ロード：一覧取得ユースケースを呼び出し、完了済みTODOのみ取得する例。
    final result = await ref
        .read(getTodoListQueryProvider)
        .call(); // 完了済みTODOのみ取得する例（条件付きクエリ）
    return result.match(
      (final failure) => throw failure,
      (final todos) => todos,
    );
  }

  void addTodoSummary(final TodoSummary todo) {
    state = state.whenData((final data) => [...data, todo]);
  }

  void removeTodoSummary(final String todoId) {
    state = state.whenData(
      (final data) => data.where((final todo) => todo.id != todoId).toList(),
    );
  }

  void updateTodoSummary({
    required final String todoId,
    required final TodoSummary Function(TodoSummary) updatedTodo,
  }) {
    state = state.whenData(
      (final data) => data
          .map((final todo) => todo.id == todoId ? updatedTodo(todo) : todo)
          .toList(),
    );
  }
}
