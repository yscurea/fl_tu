import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../domain/entity/application_settings.dart';
import '../../../../domain/repository/application_settings_repository.dart';
import '../../../../domain/repository/signed_in_user_repository.dart';
import '../../../../domain/value_object/application_config.dart';
import '../../../../infrastructure/repository/application_settings_repository.dart';
import '../../../../infrastructure/repository/signed_in_user_repository.dart';

final saveSettingsCommandProvider = Provider((final ref) {
  return SaveSettingsCommand(
    repository: ref.read(applicationSettingsRepositoryProvider),
    signedInUserRepository: ref.read(signedInUserRepositoryProvider),
  );
});

class SaveSettingsCommand {
  SaveSettingsCommand({
    required final ApplicationSettingsRepository repository,
    required final SignedInUserRepository signedInUserRepository,
  }) : _repository = repository,
       _signedInUserRepository = signedInUserRepository;
  final ApplicationSettingsRepository _repository;
  final SignedInUserRepository _signedInUserRepository;

  Future<Either<SaveSettingsException, void>> call({
    required final ApplicationConfig config,
  }) async {
    try {
      final user = await _signedInUserRepository.fetch();
      if (user == null) {
        return const Left(SaveSettingsException.notSignedIn());
      }
      final settings = ApplicationSettings(userId: user.id, config: config);
      await _repository.save(settings);
      return const Right(null);
    } on Object catch (error) {
      return Left(SaveSettingsException.unexpected(message: error.toString()));
    }
  }
}

/// Settings save errors for UI handling.
sealed class SaveSettingsException implements Exception {
  const SaveSettingsException._();
  const factory SaveSettingsException.notSignedIn() = _NotSignedIn;
  const factory SaveSettingsException.unexpected({
    required final String message,
  }) = _Unexpected;
}

class _NotSignedIn extends SaveSettingsException {
  const _NotSignedIn() : super._();
}

class _Unexpected extends SaveSettingsException {
  const _Unexpected({required this.message}) : super._();
  final String message;
}
