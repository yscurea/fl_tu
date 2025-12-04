import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../application/use_case/command/todo/create_todo.dart';

// MEMO:
//  riverpod generatorを使うとGenericsを使えるので、
//  exceptionProviderみたいな汎用的なものを使って
//  各画面でExceptionを指定することで乱立を防げるかも

/// 作成時に発生したExceptionの管理
final createTodoExceptionProvider =
    NotifierProvider.autoDispose<ErrorMessageNotifier, CreateTodoException?>(
      ErrorMessageNotifier.new,
    );

class ErrorMessageNotifier extends Notifier<CreateTodoException?> {
  @override
  CreateTodoException? build() => null;

  set exception(final CreateTodoException? value) => state = value;
}
