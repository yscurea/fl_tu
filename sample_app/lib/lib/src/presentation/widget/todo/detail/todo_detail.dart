import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../application/dto/output/todo_detail.dart';
import '../../../controller/todo/todo_detail_controller.dart';
import '../../../i18n/translations.g.dart';
import '../../../notifier/todo/detail/todo_detail_async_provider.dart';
import '../../../notifier/todo/detail/todo_detail_provider.dart';
import '../../../utils/text_controller_mixin.dart';

part 'description.dart';
part 'due.dart';
part 'title.dart';

/// [TodoDetailWidget]とその子孫ウィジェットにTODOのIDを提供するプロバイダー
///
/// 他のWidgetから参照されないようにprivateにしつつ、
/// 子孫のWidgetをファイル分けするときは
/// partとpart ofを使ってprivateでもアクセスできるようにする
final _todoIdProvider = Provider<String>((final ref) {
  throw UnimplementedError();
});

/// 詳細画面
///
/// アプリケーション層から受け取ったDTOを保持する
/// [todoDetailFamilyAsyncProvider]を使って、読み込み状態に応じたUIを表示
class TodoDetailWidget extends ConsumerWidget {
  const TodoDetailWidget({required this.todoId, super.key});

  /// ディープリンクやナビゲーションで渡されるTODOのID
  ///
  /// ディープリンクでのアクセスの場合、
  /// providerでIDを保持させるタイミングがないので素直に受け取る
  ///
  /// WidgetsBindings.instance.addPostFrameCallbackで対応できるが、
  /// １フレーム遅れるとUXが悪いので避ける
  final String todoId;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${context.t.todo.todoDetail.title}: $todoId'),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(todoDetailController(todoId).notifier).delete(context),
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: switch (ref.watch(todoDetailFamilyAsyncProvider(todoId))) {
        AsyncLoading<TodoDetail>() => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncData<TodoDetail>() => ProviderScope(
          overrides: [_todoIdProvider.overrideWithValue(todoId)],
          child: const _DetailBody(),
        ),
        AsyncError<TodoDetail>(:final error) => Center(
          child: Text(context.t.todo.todoDetail.loadFailure(cause: '$error')),
        ),
      },
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('todoId', todoId));
  }
}

/// 詳細画面の編集機能をまとめた内部ウィジェット。
///
/// - 入力値は一時的にローカル状態で保持し、確定時にユースケースへ渡します。
/// - これによりドメイン層が常に一貫した状態を保てるようになっています。
class _DetailBody extends HookConsumerWidget {
  const _DetailBody();

  /// 日付表示のフォーマット文字列
  ///
  /// constの場合は、これが原因でWidgetの再構築は起こらない
  /// わざわざproviderを定義して各widgetで扱うよりも
  /// 普通に引数に渡したほうがシンプルで良い
  ///
  /// どうせDateFormatが変わると[_CreatedAtListTile]も[_UpdatedAtListTile]
  /// ここではあえて文字列にしておくことで可読性を優
  static DateFormat dateFormat = DateFormat('y/MM/dd HH:mm');

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    // これはダメ
    // final dateFormat = DateFormat('y/MM/dd HH:mm');
    // DateFormatのインスタンスが同一でなくなると、elementツリーが再利用
    return ListView(
      padding: const .all(16),
      children: [
        const _TitleSection(),
        const SizedBox(height: 12),
        const _DescriptionSection(),
        const SizedBox(height: 12),
        const _CompletionSwitchListTile(),
        const _DueDateTile(),
        // constが引数なら変わらずconstなwidgetとして扱える
        _CreatedAtListTile(dateFormat: dateFormat),
        _UpdatedAtListTile(dateFormat: dateFormat),
      ],
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateFormat>('dateFormat', dateFormat));
  }
}

class _CompletionSwitchListTile extends ConsumerWidget {
  const _CompletionSwitchListTile();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final todoId = ref.read(_todoIdProvider);
    return SwitchListTile.adaptive(
      title: Text(context.t.todo.todoDetail.completionLabel),
      value: ref.watch(
        todoDetailFamilyProvider(todoId).select((final val) => val.isCompleted),
      ),
      onChanged: (final isCompleted) async {
        await ref
            .read(todoDetailController(todoId).notifier)
            .updateCompletion(isCompleted: isCompleted);
      },
    );
  }
}

class _CreatedAtListTile extends ConsumerWidget {
  const _CreatedAtListTile({required this.dateFormat});
  final DateFormat dateFormat;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final todoId = ref.watch(_todoIdProvider);
    return ListTile(
      leading: const Icon(Icons.schedule),
      title: Text(context.t.todo.todoDetail.createdAtLabel),
      subtitle: Text(
        dateFormat.format(
          ref.watch(
            todoDetailFamilyProvider(
              todoId,
            ).select((final val) => val.createdAt),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateFormat>('dateFormat', dateFormat));
  }
}

class _UpdatedAtListTile extends ConsumerWidget {
  const _UpdatedAtListTile({required this.dateFormat});
  final DateFormat dateFormat;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final todoId = ref.watch(_todoIdProvider);
    return ListTile(
      leading: const Icon(Icons.update),
      title: Text(context.t.todo.todoDetail.updatedAtLabel),
      subtitle: Text(
        dateFormat.format(
          ref.watch(
            todoDetailFamilyProvider(
              todoId,
            ).select((final val) => val.updatedAt),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateFormat>('dateFormat', dateFormat));
  }
}
