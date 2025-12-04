import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../application/dto/input/auth/sign_in_credentials.dart';
import '../../../application/use_case/command/auth/sign_in_user.dart';
import '../../notifier/auth/sign_in_form_provider.dart';

final signInControllerProvider = NotifierProvider<SignInController, void>(
  SignInController.new,
);

class SignInController extends Notifier<void> {
  @override
  void build() {}

  Future<void> submit({
    required final BuildContext context,
    required final GlobalKey<FormState> formKey,
  }) async {
    final formState = ref.read(signInFormProvider);
    final state = formKey.currentState;
    if (state == null || !state.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(signInFormProvider.notifier).setSubmitting(true);
    final messenger = ScaffoldMessenger.of(context);
    final credentials = SignInCredentials(
      email: formState.email.trim(),
      password: formState.password,
    );
    final result = await ref.read(signInUserCommandProvider).call(credentials);
    result.fold(
      (final error) {
        messenger.showSnackBar(
          SnackBar(content: Text('Failed to sign in: ${error.message}')),
        );
      },
      (final _) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Signed in successfully')),
        );
        if (context.mounted) {
          context.go('/list');
        }
      },
    );
  }
}
