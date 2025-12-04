import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../application/use_case/command/todo/update_todo_field.dart';

/// 更新時に発生したExceptionの管理
final updateTodoExceptionProvider =
    NotifierProvider.autoDispose<ErrorMessageNotifier, UpdateTodoException?>(
      ErrorMessageNotifier.new,
    );

class ErrorMessageNotifier extends Notifier<UpdateTodoException?> {
  @override
  UpdateTodoException? build() => null;

  set exception(final UpdateTodoException? value) => state = value;
}
