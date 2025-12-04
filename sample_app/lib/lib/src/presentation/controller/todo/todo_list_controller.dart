import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../application/use_case/command/todo/delete_todo.dart';
import '../../../application/use_case/command/todo/update_todo_field.dart';
import '../../notifier/todo/list/todo_list_async_provider.dart';
import '../../widget/todo/delete_confirm_dialog.dart';

/// 一覧画面用のController
final todoListController = NotifierProvider<TodoListController, void>(
  TodoListController.new,
);

class TodoListController extends Notifier<void> {
  @override
  void build() {}

  Future<void> toggleCompletion({required final String todoId}) async {
    // 楽観的更新
    final currentTodo = ref
        .read(todoListAsyncProvider)
        .value
        .firstWhereOrNull((final todo) => todo.id == todoId);
    final oldCompletion = currentTodo?.isCompleted;
    if (oldCompletion == null) {
      return;
    }
    ref
        .read(todoListAsyncProvider.notifier)
        .updateTodoSummary(
          todoId: todoId,
          updatedTodo: (final todo) {
            return todo.copyWith(isCompleted: !oldCompletion);
          },
        );
    final result = await ref
        .read(updateTodoFieldCommandProvider)
        .updateCompletion(todoId: todoId, isCompleted: !oldCompletion);
    result.match((final error) {
      // エラー時はロールバック
      ref
          .read(todoListAsyncProvider.notifier)
          .updateTodoSummary(
            todoId: todoId,
            updatedTodo: (final todo) {
              return todo.copyWith(isCompleted: oldCompletion);
            },
          );
    }, (_) => null);
  }

  Future<void> delete({
    required final BuildContext context,
    required final String todoId,
    final void Function(DeleteTodoException e)? onException,
  }) async {
    // Controllerから確認ダイアログ表示
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (final context) => const DeleteConfirmDialog(),
    );
    if (!context.mounted || !(shouldDelete ?? false)) {
      return;
    }
    // 削除コマンド実行
    // ここは楽観的更新しない例
    // 楽観で削除した後に失敗したとき、順番がおかしくなる可能性があるため
    final result = await ref.read(deleteTodoCommandProvider).call(id: todoId);
    result.match(
      (final e) => onException?.call(e),
      (_) => ref.read(todoListAsyncProvider.notifier).removeTodoSummary(todoId),
    );
  }

  void refresh() {
    ref.invalidate(todoListAsyncProvider, asReload: true);
  }
}
