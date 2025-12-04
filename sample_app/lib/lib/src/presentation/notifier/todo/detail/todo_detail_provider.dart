import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../application/dto/output/todo_detail.dart';
import 'todo_detail_async_provider.dart';

/// 詳細画面のTODO情報保持
final todoDetailFamilyProvider = NotifierProvider.autoDispose
    .family<TodoDetailNotifier, TodoDetail, String>(TodoDetailNotifier.new);

/// 詳細画面のViewModel的役割を担うクラス。
///
/// DDDではプレゼンテーション層がアプリケーション層のユースケースを利用し、
/// ドメイン知識は保持しないのがポイントです。
class TodoDetailNotifier extends Notifier<TodoDetail> {
  TodoDetailNotifier(this.todoId);
  final String todoId;

  @override
  TodoDetail build() {
    return switch (ref.watch(todoDetailFamilyAsyncProvider(todoId))) {
      AsyncData<TodoDetail>(:final value) => value,
      // async側で読み込めてないときにアクセスされることを想定していない
      _ => throw Exception('TODO detail is not loaded yet.'),
    };
  }

  set title(final String value) {
    state = state.copyWith(title: value);
  }

  set description(final String? value) {
    state = state.copyWith(
      description: value == null ? const None() : Some(value),
    );
  }

  set dueDate(final DateTime? value) {
    state = state.copyWith(dueDate: value == null ? const None() : Some(value));
  }

  set isCompleted(final bool value) {
    state = state.copyWith(isCompleted: value);
  }

  set updatedAt(final DateTime value) {
    state = state.copyWith(updatedAt: value);
  }
}
