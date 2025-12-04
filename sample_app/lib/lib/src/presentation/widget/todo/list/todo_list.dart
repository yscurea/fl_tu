import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../application/dto/output/todo_summary.dart';
import '../../../../application/use_case/command/auth/sign_out_user.dart';
import '../../../../application/use_case/command/todo/delete_todo.dart';
import '../../../../application/use_case/query/auth/current_signed_in_user.dart';
import '../../../controller/todo/add_todo_controller.dart';
import '../../../controller/todo/todo_list_controller.dart';
import '../../../i18n/translations.g.dart';
import '../../../notifier/todo/list/todo_list_async_provider.dart';

/// 一覧画面
///
/// - プレゼンテーション層の役割は「ユーザー操作を受け取り、
///   アプリケーション層のユースケースを呼び出す」こと。
/// - 状態やビジネスルールは[TodoListNotifier]やアプリケーション層に隠蔽されています。
class TodoListWidget extends ConsumerWidget {
  const TodoListWidget({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t.todo.todoList.title),
        actions: [
          IconButton(
            onPressed: ref.read(todoListController.notifier).refresh,
            icon: const Icon(Icons.refresh),
          ),
          const _UserMenuButton(),
        ],
      ),
      body: const _TodoListBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await ref.read(addTodoController.notifier).openAddTodoDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// 一覧部分
class _TodoListBody extends ConsumerWidget {
  const _TodoListBody();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return switch (ref.watch(todoListAsyncProvider)) {
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      AsyncData(value: final todos) when todos.isEmpty => Center(
        child: Text(context.t.todo.todoList.empty),
      ),
      AsyncData(value: final todos) => Consumer(
        builder: (final context, final ref, _) {
          return ListView.builder(
            padding: const .symmetric(vertical: 8, horizontal: 16),
            itemBuilder: (final context, final index) {
              return _TodoItemWidget(todo: todos[index]);
            },
            itemCount: todos.length,
          );
        },
      ),
      AsyncError(:final error) => Center(
        child: Column(
          mainAxisSize: .min,
          spacing: 12,
          children: [
            Text(error.toString()),
            FilledButton(
              onPressed: () {
                ref.read(todoListController.notifier).refresh();
              },
              child: Text(context.t.todo.retry),
            ),
          ],
        ),
      ),
    };
  }
}

enum _UserMenuAction { signOut }

class _UserMenuButton extends ConsumerWidget {
  const _UserMenuButton();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final authState = ref.watch(currentSignedInUserProvider);
    return authState.when(
      data: (final user) {
        if (user == null) {
          return IconButton(
            tooltip: 'Sign in',
            icon: const Icon(Icons.login),
            onPressed: () {
              context.go('/sign-in');
            },
          );
        }
        final normalizedEmail = user.email.trim();
        final initials = normalizedEmail.isNotEmpty
            ? normalizedEmail[0].toUpperCase()
            : '?';
        return PopupMenuButton<_UserMenuAction>(
          tooltip: user.email,
          onSelected: (final action) async {
            if (action == _UserMenuAction.signOut) {
              final result = await ref.read(signOutUserCommandProvider).call();
              result.fold(
                (final error) {
                  if (!context.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to sign out: ${error.message}'),
                    ),
                  );
                },
                (final _) {
                  if (!context.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Signed out')));
                  context.go('/sign-in');
                },
              );
            }
          },
          itemBuilder: (_) {
            return [
              PopupMenuItem<_UserMenuAction>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Text(
                      'Signed in as',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<_UserMenuAction>(
                value: _UserMenuAction.signOut,
                child: Text('Sign out'),
              ),
            ];
          },
          child: CircleAvatar(child: Text(initials)),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (final _, final stackTrace) {
        debugPrintStack(stackTrace: stackTrace);
        return IconButton(
          tooltip: 'Reload user',
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () {
            ref.invalidate(currentSignedInUserProvider);
          },
        );
      },
    );
  }
}

/// アイテムウィジェット用のMixin
///
/// watchの構文が長い場合はこのようにMixin化すると楽
mixin _TodoItemWidgetMixin {
  T? watchSelect<T>({
    required final WidgetRef ref,
    required final int index,
    required final T? Function(TodoSummary) selector,
  }) {
    return ref.watch(
      todoListAsyncProvider.select((final val) {
        return switch (val) {
          AsyncLoading<List<TodoSummary>>() => null,
          AsyncData<List<TodoSummary>>(value: final todos) => selector(
            todos[index],
          ),
          AsyncError<List<TodoSummary>>() => null,
        };
      }),
    );
  }
}

class _TodoItemWidget extends ConsumerWidget with _TodoItemWidgetMixin {
  const _TodoItemWidget({required this.todo});
  final TodoSummary todo;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return Card(
      child: ListTile(
        onTap: () async {
          await context.push('/list/detail/${todo.id}');
        },
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) async {
            await ref
                .read(todoListController.notifier)
                .toggleCompletion(todoId: todo.id);
          },
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: (todo.dueDate != null)
            ? Text(
                context.t.todo.todoList.dueDateLabel(
                  date: DateFormat('y/MM/dd').format(todo.dueDate!),
                ),
              )
            : null,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            await ref
                .read(todoListController.notifier)
                .delete(
                  context: context,
                  todoId: todo.id,
                  onException: (final e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      _buildDeleteTodoExceptionSnackbar(e, context),
                    );
                  },
                );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<TodoSummary>('todo', todo));
  }

  SnackBar _buildDeleteTodoExceptionSnackbar(
    final DeleteTodoException e,
    final BuildContext context,
  ) {
    return SnackBar(
      content: Text(switch (e) {
        NotFoundException() => context.t.todo.todoList.deleteError.notFound,
        DeleteTodoNetworkException() =>
          context.t.todo.todoList.deleteError.network,
      }),
    );
  }
}
