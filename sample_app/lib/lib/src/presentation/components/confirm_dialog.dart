import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../i18n/translations.g.dart';

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({required this.message, super.key});
  final String message;

  @override
  Widget build(final BuildContext context) {
    final t = context.t;
    return AlertDialog(
      title: Text(t.components.confirm),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.components.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.components.confirm),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}
