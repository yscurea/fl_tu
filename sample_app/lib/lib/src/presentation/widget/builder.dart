import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../notifier/common/global_shortcuts_provider.dart';
import '../notifier/common/loading_state_provider.dart';

class MyBuilder extends HookConsumerWidget {
  const MyBuilder({required this.child, super.key});
  final Widget? child;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    // 画面全体で使用できるショートカットなどを定義しておくと便利
    return Shortcuts(
      shortcuts: ref.watch(globalShortcutsProvider),
      debugLabel: 'Global Shortcuts',
      child: Actions(
        actions: const {},
        child: Stack(
          children: <Widget>[
            if (child != null) Positioned.fill(child: child!),
            // loadingを上に置くことで、ローディングを表示しつつ
            // 表示中一切画面操作できない強いローディングを実現
            // 必要なときに使う
            const Positioned.fill(child: Visibility(child: _LoadingWidget())),
          ],
        ),
      ),
    );
  }
}

class _LoadingWidget extends ConsumerWidget {
  const _LoadingWidget();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return Visibility(
      visible: ref.watch(loadingStateProvider),
      child: const SizedBox.expand(
        child: ColoredBox(
          color: Colors.black45,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
