import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/repository/signed_in_user_repository.dart';
import '../../../../infrastructure/repository/signed_in_user_repository.dart';

final signOutUserCommandProvider = Provider(
  (final ref) =>
      SignOutUserCommand(repository: ref.read(signedInUserRepositoryProvider)),
);

class SignOutUserCommand {
  SignOutUserCommand({required final SignedInUserRepository repository})
    : _repository = repository;

  final SignedInUserRepository _repository;

  Future<Either<SignOutFailedException, void>> call({
    final String sessionId = SignedInUserRepository.defaultSessionId,
  }) async {
    try {
      await _repository.clear(sessionId: sessionId);
      return const Right(null);
    } on Object catch (error) {
      return Left(SignOutFailedException(message: error.toString()));
    }
  }
}

class SignOutFailedException implements Exception {
  SignOutFailedException({required this.message});
  final String message;
}
