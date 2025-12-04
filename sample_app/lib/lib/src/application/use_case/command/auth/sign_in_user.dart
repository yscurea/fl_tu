import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/entity/signed_in_user.dart';
import '../../../../domain/repository/signed_in_user_repository.dart';
import '../../../../domain/value_object/auth_credentials.dart';
import '../../../../infrastructure/api/auth_api_client.dart';
import '../../../../infrastructure/repository/signed_in_user_repository.dart';
import '../../../dto/input/auth/sign_in_credentials.dart';

final signInUserCommandProvider = Provider(
  (final ref) => SignInUserCommand(
    repository: ref.read(signedInUserRepositoryProvider),
    authApiClient: ref.read(authApiClientProvider),
  ),
);

/// サインイン操作のアプリケーションサービス。
///
/// - UIからemail/passwordを受け取り、APIを呼び出す
/// - APIレスポンスをドメインエンティティへ組み立て
/// - リポジトリへ保存して以降のユースケースが参照できるようにする
class SignInUserCommand {
  SignInUserCommand({
    required final SignedInUserRepository repository,
    required final AuthApiClient authApiClient,
  }) : _repository = repository,
       _authApiClient = authApiClient;

  final SignedInUserRepository _repository;
  final AuthApiClient _authApiClient;

  Future<Either<SignInFailedException, SignedInUser>> call(
    final SignInCredentials credentials, {
    final String sessionId = SignedInUserRepository.defaultSessionId,
  }) async {
    try {
      final response = await _authApiClient.signIn(
        email: credentials.email,
        password: credentials.password,
      );
      final user = SignedInUser(
        id: response.userId,
        email: response.email,
        displayName: response.displayName,
        credentials: AuthCredentials(
          accessToken: response.accessToken,
          refreshToken: response.refreshToken,
          tokenType: response.tokenType,
          expiresAt: response.expiresAt,
        ),
      );
      await _repository.save(user, sessionId: sessionId);
      return Right(user);
    } on AuthApiException catch (error) {
      return Left(SignInFailedException(message: error.message));
    }
  }
}

class SignInFailedException implements Exception {
  SignInFailedException({required this.message});
  final String message;
}
