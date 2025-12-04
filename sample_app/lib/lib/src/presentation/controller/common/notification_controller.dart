import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../notifier/common/messenger_key_provider.dart';
import '../../state/notification_category.dart';

/// どこからでも通知を表示するためのコントローラー
final notificationController = NotifierProvider<NotificationController, void>(
  NotificationController.new,
);

class NotificationController extends Notifier<void> {
  @override
  void build() {}

  /// スナックバーを表示する
  void showSnackBar({
    required final NotificationCategory category,
    required final String Function(BuildContext context) messageBuilder,
    final bool showCloseIcon = true,
    final Duration? duration,
    final bool hideCurrentSnackBar = true,
  }) {
    final key = ref.read(messengerKeyProvider);
    if (hideCurrentSnackBar) {
      key.currentState?.hideCurrentSnackBar();
    }
    final context = key.currentContext;
    if (context == null) {
      return;
    }
    key.currentState?.showSnackBar(
      SnackBar(
        width: min(
          MediaQuery.of(context).size.width * 0.8,
          _getTextSize(messageBuilder(context)).width + 200,
        ),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: showCloseIcon,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(
          children: [
            Icon(category.icon, color: category.color),
            const SizedBox(width: 8),
            Text(messageBuilder(context)),
          ],
        ),
        duration: duration ?? const Duration(milliseconds: 4000),
      ),
    );
  }

  Size _getTextSize(final String text) {
    const style = TextStyle(
      fontSize: 12,
      letterSpacing: 0.67,
      fontWeight: FontWeight.w300,
    );
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 300);
    return textPainter.size;
  }
}
