/// サインインフォームの状態
class SignInFormState {
  const SignInFormState({
    required this.email,
    required this.password,
    required this.obscurePassword,
  });

  factory SignInFormState.initial() => const SignInFormState(
    email: 'demo@example.com',
    password: 'password',
    obscurePassword: true,
  );

  final String email;
  final String password;
  final bool obscurePassword;

  SignInFormState copyWith({
    final String? email,
    final String? password,
    final bool? obscurePassword,
    final bool? isSubmitting,
  }) {
    return SignInFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
    );
  }
}
