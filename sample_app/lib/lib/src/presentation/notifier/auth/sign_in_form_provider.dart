import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../state/auth/sign_in_form_state.dart';

/// サインイン画面のフォーム値を管理するNotifier
final signInFormProvider =
    NotifierProvider.autoDispose<SignInFormNotifier, SignInFormState>(
      SignInFormNotifier.new,
    );

class SignInFormNotifier extends Notifier<SignInFormState> {
  @override
  SignInFormState build() => SignInFormState.initial();

  void updateEmail(final String email) => state = state.copyWith(email: email);

  void updatePassword(final String password) =>
      state = state.copyWith(password: password);

  void togglePasswordVisibility() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void setSubmitting(final bool isSubmitting) =>
      state = state.copyWith(isSubmitting: isSubmitting);

  void reset() => state = SignInFormState.initial();
}
