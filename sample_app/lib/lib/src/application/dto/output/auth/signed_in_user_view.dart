import '../../../../domain/entity/signed_in_user.dart';

/// UI層に返却するためのユーザー情報DTO。
class SignedInUserView {
  const SignedInUserView({
    required this.userId,
    required this.email,
    required this.hasValidToken,
    this.displayName,
  });

  factory SignedInUserView.fromEntity(final SignedInUser entity) {
    return SignedInUserView(
      userId: entity.id,
      email: entity.email,
      displayName: entity.displayName,
      hasValidToken: entity.hasValidAccessToken,
    );
  }

  final String userId;
  final String email;
  final String? displayName;
  final bool hasValidToken;
}
