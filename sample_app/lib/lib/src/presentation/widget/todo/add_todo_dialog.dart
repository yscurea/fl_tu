import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../application/dto/input/todo/new_todo.dart';
import '../../../application/use_case/command/todo/create_todo.dart';
import '../../../common/util.dart';
import '../../controller/todo/add_todo_controller.dart';
import '../../i18n/translations.g.dart';
import '../../notifier/todo/create/error_message_provider.dart';
import '../../notifier/todo/create/new_todo_provider.dart';
import '../../utils/text_controller_mixin.dart';

/// 新規作成するためのダイアログ。
///
/// - ユーザー入力（タイトル等）を受け取り、
///   [NewTodo] DTOに詰めてアプリケーション層へ渡します。
/// - UIは値をバリデーションするだけで、ドメインルールはユースケース側へ委譲します。
class AddTodoDialog extends HookConsumerWidget
    with TextEditingControllerUtilMixin {
  const AddTodoDialog({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    // この画面でしか使わないような状態はHooksで管理する

    // UI時点における各入力値のvalidationを行うためのFormKey
    // ユーザーが入力している時点でどんな入力値が期待されているかを知らせるのが主
    final formKey = useMemoized(GlobalKey<FormState>.new);
    // 送信中かどうか、送信中なら操作を無効化するためのフラグ
    final submitting = useState(false);

    return Form(
      key: formKey,
      // FocusTraversalGroup + OrderedTraversalPolicyで
      // ストレート情報を入力しているときにスムーズに移動できるように
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: AlertDialog(
          title: Text(context.t.todo.todoList.addTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              // Offstageは頻繁に表示非表示が切り替わる場合パフォーマンスで優れている
              // Offstage(
              //   offstage: ref.watch(
              //     errorMessageProvider.select((final val) => val == null),
              //   ),
              //   child: const _ErrorMessageWidget(),
              // ),
              // ifだと、切り替わるごとにツリーの再構築を行うが、
              // 頻繁に切り替わらないならこちらの方がシンプル
              if (ref.watch(createTodoExceptionProvider) != null)
                // nullじゃないことが確定しているが、??演算子を使うほうが安全
                const _ErrorMessageWidget(),
              FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: HookConsumer(
                  builder: (final context, final ref, _) {
                    final titleController = useTextEditingController();
                    watchControllerValue(
                      controller: titleController,
                      currentValue: ref.watch(
                        newTodoProvider.select((final val) => val.title),
                      ),
                    );
                    return TextField(
                      // このダイアログが開かれたときに最初にフォーカスされるように
                      autofocus: true,
                      controller: titleController,
                      enabled: !submitting.value,
                      onChanged: (final value) {
                        ref.read(newTodoProvider.notifier).title = value;
                      },
                      decoration: InputDecoration(
                        labelText: context.t.todo.todoEditor.titleLabel,
                        hintText: context.t.todo.todoEditor.titleHint,
                      ),
                      // Enterで次の入力欄に移動できるように
                      textInputAction: TextInputAction.next,
                    );
                  },
                ),
              ),
              FocusTraversalOrder(
                order: const NumericFocusOrder(2),
                child: HookConsumer(
                  builder: (final context, final ref, _) {
                    final descriptionController = useTextEditingController();
                    watchControllerValue(
                      currentValue: ref.watch(
                        newTodoProvider.select((final val) => val.description),
                      ),
                      controller: descriptionController,
                    );
                    return TextField(
                      controller: descriptionController,
                      enabled: !submitting.value,
                      onChanged: (final value) {
                        ref.read(newTodoProvider.notifier).description = value;
                      },
                      decoration: InputDecoration(
                        labelText: context.t.todo.todoEditor.descriptionLabel,
                        hintText: context.t.todo.todoEditor.descriptionHint,
                      ),
                      textInputAction: TextInputAction.next,
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t.todo.todoEditor.dueDateLabel(
                        date: ref.watch(
                          newTodoProvider.select((final val) {
                            return val.dueDate?.format('yyyy/MM/dd') ?? '';
                          }),
                        ),
                      ),
                    ),
                  ),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(3),
                    child: TextButton(
                      onPressed: submitting.value
                          ? null
                          : () async {
                              await ref
                                  .read(newTodoProvider.notifier)
                                  .selectDueDate(context);
                            },
                      child: Text(context.t.todo.select),
                    ),
                  ),
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(6),
                    child: IconButton(
                      onPressed: submitting.value
                          ? null
                          : ref.read(newTodoProvider.notifier).clearDueDate,
                      icon: const Icon(Icons.clear),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(5),
              child: TextButton(
                onPressed: submitting.value
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(context.t.todo.cancel),
              ),
            ),
            FocusTraversalOrder(
              order: const NumericFocusOrder(4),
              child: FilledButton(
                onPressed: submitting.value
                    ? null
                    : () async {
                        if (formKey.isInvalid()) return;
                        submitting.value = true;
                        await ref
                            .read(addTodoController.notifier)
                            .submitNewTodo();
                        if (!context.mounted) return;
                        submitting.value = false;
                        Navigator.pop(context);
                        // submitは何もthrowしない想定なのでtryは不要
                        // try {
                        //   await ref.read(newTodoProvider.notifier).submit();
                        // } finally {
                        //   if (context.mounted) {
                        //     submitting.value = false;
                        //   }
                        // }
                      },
                child: submitting.value
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.t.todo.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorMessageWidget extends ConsumerWidget {
  const _ErrorMessageWidget();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        ref.watch(
          createTodoExceptionProvider.select((final val) {
            return val?.toMessage(context) ?? '';
          }),
        ),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}

extension _CreateTodoExceptionMessage on CreateTodoException {
  String toMessage(final BuildContext context) {
    return switch (this) {
      CreateTodoInvalidInputException() =>
        context.t.todo.error.create.invalidInput(details: ''),
      CreateTodoAlreadyExistsException() =>
        context.t.todo.error.create.alreadyExists,
      CreateTodoNetworkException() => context.t.todo.error.create.network,
      CreateTodoUnknownException() => context.t.todo.error.create.unknown,
    };
  }
}
