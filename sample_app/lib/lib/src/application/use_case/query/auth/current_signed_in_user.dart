import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../infrastructure/repository/signed_in_user_repository.dart';
import '../../../dto/output/auth/signed_in_user_view.dart';

final currentSignedInUserBySessionProvider =
    StreamProvider.family<SignedInUserView?, String>((
      final ref,
      final sessionId,
    ) {
      final repository = ref.watch(signedInUserRepositoryProvider);
      return repository
          .watch(sessionId: sessionId)
          .map(
            (final entity) =>
                entity == null ? null : SignedInUserView.fromEntity(entity),
          );
    });

final currentSignedInUserProvider = StreamProvider<SignedInUserView?>((
  final ref,
) {
  final repository = ref.watch(signedInUserRepositoryProvider);
  return repository.watch().map(
    (final entity) =>
        entity == null ? null : SignedInUserView.fromEntity(entity),
  );
});
