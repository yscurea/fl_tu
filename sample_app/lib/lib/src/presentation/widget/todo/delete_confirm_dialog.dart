import 'package:flutter/material.dart';

import '../../components/confirm_dialog.dart';
import '../../i18n/translations.g.dart';

class DeleteConfirmDialog extends StatelessWidget {
  const DeleteConfirmDialog({super.key});

  @override
  Widget build(final BuildContext context) {
    return ConfirmDialog(message: context.t.todo.todoList.deleteDialog.message);
  }
}
