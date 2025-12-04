import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../application/dto/output/todo_summary.dart';
import '../../../application/use_case/command/todo/create_todo.dart';
import '../../notifier/todo/create/error_message_provider.dart';
import '../../notifier/todo/create/new_todo_provider.dart';
import '../../notifier/todo/list/todo_list_async_provider.dart';
import '../../widget/todo/add_todo_dialog.dart';

/// 追加用のController
final addTodoController = NotifierProvider<AddTodoController, void>(
  AddTodoController.new,
);

class AddTodoController extends Notifier<void> {
  @override
  void build() {}

  /// 新しいToDoを追加して、一覧を更新する。
  ///
  /// ControllerはUI側のユースケースのように振る舞い、
  /// 複数のNotifierの連携を担当する
  Future<void> openAddTodoDialog(final BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (final context) => const AddTodoDialog(),
    );
  }

  Future<void> submitNewTodo() async {
    final newTodo = ref.read(newTodoProvider);
    final result = await ref
        .read(createTodoCommandProvider)
        .call(newTodo: newTodo);
    result.match(
      (final exception) {
        ref.read(createTodoExceptionProvider.notifier).exception = exception;
      },
      (final todoDetail) {
        ref
            .read(todoListAsyncProvider.notifier)
            .addTodoSummary(
              TodoSummary(
                id: todoDetail.id,
                title: todoDetail.title,
                dueDate: todoDetail.dueDate,
                isCompleted: todoDetail.isCompleted,
              ),
            );
      },
    );
  }
}
