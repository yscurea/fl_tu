import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../application/use_case/command/todo/delete_todo.dart';
import '../../../application/use_case/command/todo/update_todo_field.dart';
import '../../navigation/app_router.dart';
import '../../notifier/todo/detail/error_message_provider.dart';
import '../../notifier/todo/detail/todo_detail_provider.dart';
import '../../notifier/todo/list/todo_list_async_provider.dart';
import '../../widget/todo/delete_confirm_dialog.dart';

/// 詳細画面用のController
final todoDetailController =
    NotifierProvider.family<UpdateTodoController, void, String>(
      (final todoId) => UpdateTodoController(todoId: todoId),
    );

class UpdateTodoController extends Notifier<void> {
  UpdateTodoController({required this.todoId});
  final String todoId;

  @override
  void build() {}

  Future<void> delete(final BuildContext context) async {
    // Controllerから確認ダイアログ表示
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (final context) => const DeleteConfirmDialog(),
    );
    if (!context.mounted || !(shouldDelete ?? false)) {
      return;
    }
    final result = await ref.read(deleteTodoCommandProvider).call(id: todoId);
    result.match(
      (final failure) {
        return;
      },
      (_) {
        ref.read(todoListAsyncProvider.notifier).removeTodoSummary(todoId);
        ref.read(appRouterProvider).pop();
      },
    );
  }

  Future<void> updateTitle(final String title) async {
    final result = await ref
        .read(updateTodoFieldCommandProvider)
        .updateTitle(todoId: todoId, title: title);
    return result.match(
      (final failure) {
        ref.read(updateTodoExceptionProvider.notifier).exception = failure;
      },
      (_) {
        ref.read(todoDetailFamilyProvider(todoId).notifier).title = title;
        ref
            .read(todoListAsyncProvider.notifier)
            .updateTodoSummary(
              todoId: todoId,
              updatedTodo: (final summary) {
                return summary.copyWith(title: title);
              },
            );
      },
    );
  }

  Future<void> updateDescription(final String? description) async {
    final result = await ref
        .read(updateTodoFieldCommandProvider)
        .updateDescription(todoId: todoId, description: description);
    return result.match(
      (final failure) {
        ref.read(updateTodoExceptionProvider.notifier).exception = failure;
      },
      (_) {
        ref.read(todoDetailFamilyProvider(todoId).notifier).description =
            description;
      },
    );
  }

  Future<void> updateDueDate(final DateTime? dueDate) async {
    /// 締切更新ユースケースを呼び出し、成功時は状態を無効化して最新化。
    final result = await ref
        .read(updateTodoFieldCommandProvider)
        .updateDueDate(todoId: todoId, dueDate: dueDate);
    result.match(
      (final failure) {
        ref.read(updateTodoExceptionProvider.notifier).exception = failure;
      },
      (_) {
        ref.read(todoDetailFamilyProvider(todoId).notifier).dueDate = dueDate;
        ref
            .read(todoListAsyncProvider.notifier)
            .updateTodoSummary(
              todoId: todoId,
              updatedTodo: (final summary) {
                return summary.copyWith(dueDate: dueDate);
              },
            );
      },
    );
  }

  /// 完了状態更新ユースケースを利用。楽観的更新は行わずシンプルに再取得しています。
  Future<void> updateCompletion({required final bool isCompleted}) async {
    final result = await ref
        .read(updateTodoFieldCommandProvider)
        .updateCompletion(todoId: todoId, isCompleted: isCompleted);
    return result.match(
      (final failure) {
        ref.read(updateTodoExceptionProvider.notifier).exception = failure;
      },
      (_) {
        ref.read(todoDetailFamilyProvider(todoId).notifier).isCompleted =
            isCompleted;
        ref
            .read(todoListAsyncProvider.notifier)
            .updateTodoSummary(
              todoId: todoId,
              updatedTodo: (final summary) {
                return summary.copyWith(isCompleted: isCompleted);
              },
            );
      },
    );
  }
}
