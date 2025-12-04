import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../application/use_case/command/auth/sign_in_user.dart'
    show SignInUserCommand;
import '../../../application/use_case/query/auth/current_signed_in_user.dart';
import '../../controller/auth/sign_in_controller.dart';
import '../../i18n/translations.g.dart';
import '../../notifier/auth/sign_in_form_provider.dart';
import '../../utils/text_controller_mixin.dart';

/// アプリ全体の認証を司るシンプルなサインイン画面。
///
/// - メールアドレス／パスワードを入力して[SignInUserCommand]を実行
/// - 既にサインイン済みの場合はTODO一覧へ遷移するためのCTAを表示
class SignInPage extends HookConsumerWidget {
  const SignInPage({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final authState = ref.watch(currentSignedInUserProvider);
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.auth.signIn.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: authState.when(
              data: (final user) {
                if (user != null) {
                  return _SignedInPanel(userEmail: user.email);
                }
                return const _SignInForm();
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (final error, final stackTrace) {
                debugPrintStack(stackTrace: stackTrace);
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    Text(error.toString(), textAlign: TextAlign.center),
                    FilledButton(
                      onPressed: () {
                        ref.invalidate(currentSignedInUserProvider);
                      },
                      child: Text(t.auth.signIn.retry),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SignInForm extends HookConsumerWidget
    with TextEditingControllerUtilMixin {
  const _SignInForm();

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final formState = ref.watch(signInFormProvider);
    final t = context.t;
    final isSubmitting = useState<bool>(false);

    watchControllerValue(
      controller: emailController,
      currentValue: formState.email,
    );
    watchControllerValue(
      controller: passwordController,
      currentValue: formState.password,
    );

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: t.auth.signIn.emailField.label,
                  prefixIcon: const Icon(Icons.alternate_email),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: !isSubmitting.value,
                onChanged: ref.read(signInFormProvider.notifier).updateEmail,
                validator: (final value) {
                  if (value == null || value.trim().isEmpty) {
                    return t.auth.signIn.emailField.requiredError;
                  }
                  if (!value.contains('@')) {
                    return t.auth.signIn.emailField.invalidError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: passwordController,
                decoration: InputDecoration(
                  labelText: t.auth.signIn.passwordField.label,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: isSubmitting.value
                        ? null
                        : ref
                              .read(signInFormProvider.notifier)
                              .togglePasswordVisibility,
                    icon: Icon(
                      formState.obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                obscureText: formState.obscurePassword,
                textInputAction: TextInputAction.done,
                enabled: !isSubmitting.value,
                onChanged: ref.read(signInFormProvider.notifier).updatePassword,
                onFieldSubmitted: (_) {
                  unawaited(
                    ref
                        .read(signInControllerProvider.notifier)
                        .submit(context: context, formKey: formKey),
                  );
                },
                validator: (final value) {
                  if (value == null || value.isEmpty) {
                    return t.auth.signIn.passwordField.requiredError;
                  }
                  if (value.length < 4) {
                    return t.auth.signIn.passwordField.tooShortError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSubmitting.value
                      ? null
                      : () {
                          unawaited(
                            ref
                                .read(signInControllerProvider.notifier)
                                .submit(context: context, formKey: formKey),
                          );
                        },
                  icon: isSubmitting.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.login),
                  label: Text(
                    isSubmitting.value
                        ? t.auth.signIn.submitButton.loading
                        : t.auth.signIn.submitButton.idle,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(t.auth.signIn.demoNotice, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignedInPanel extends StatelessWidget {
  const _SignedInPanel({required this.userEmail});

  final String userEmail;

  @override
  Widget build(final BuildContext context) {
    final t = context.t;
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Icon(Icons.verified_user, size: 48),
            Text(
              t.auth.signIn.signedInPanel.heading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              userEmail,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            FilledButton.icon(
              onPressed: () => context.go('/list'),
              icon: const Icon(Icons.arrow_forward),
              label: Text(t.auth.signIn.signedInPanel.goToListCta),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(final DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('userEmail', userEmail));
  }
}
