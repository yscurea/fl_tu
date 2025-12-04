import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../application/dto/input/todo/new_todo.dart';
import '../../../i18n/translations.g.dart';
import '../../settings/locale_provider.dart';

/// 新規作成しようとしているTODOを管理
final newTodoProvider = NotifierProvider.autoDispose<NewTodoNotifier, NewTodo>(
  NewTodoNotifier.new,
);

class NewTodoNotifier extends Notifier<NewTodo> {
  @override
  NewTodo build() => NewTodo.empty();

  set title(final String value) => state = state.copyWith(title: value);
  set description(final String value) =>
      state = state.copyWith(description: Some(value));

  // 期限を設定する方法はpickerかクリアの二択に制限する
  // setterは用意しないことで、確実にpickerから設定させる
  void clearDueDate() => state = state.copyWith(dueDate: const None());
  Future<void> selectDueDate(final BuildContext context) async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 10),
      locale: ref.read(localeProvider).flutterLocale,
    );
    if (!ref.mounted) return;
    if (selectedDate != null) {
      state = state.copyWith(dueDate: Some(selectedDate));
    }
  }
}
