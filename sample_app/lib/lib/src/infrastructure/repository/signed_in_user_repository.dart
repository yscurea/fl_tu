import 'dart:async';

// ignore_for_file: close_sinks

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/entity/signed_in_user.dart';
import '../../domain/repository/signed_in_user_repository.dart';

final signedInUserRepositoryProvider = Provider<SignedInUserRepository>((
  final ref,
) {
  final repository = SignedInUserRepositoryImpl();
  ref.onDispose(repository.dispose);
  return repository;
});

/// メモリ上で複数セッションを安全に扱える実装。
class SignedInUserRepositoryImpl implements SignedInUserRepository {
  SignedInUserRepositoryImpl()
    : _allController = StreamController<Map<String, SignedInUser?>>.broadcast();

  final Map<String, SignedInUser?> _sessions = <String, SignedInUser?>{};
  final Map<String, StreamController<SignedInUser?>> _sessionControllers =
      <String, StreamController<SignedInUser?>>{};
  final StreamController<Map<String, SignedInUser?>> _allController;

  @override
  Future<void> clear({
    final String sessionId = SignedInUserRepository.defaultSessionId,
  }) async {
    _sessions.remove(sessionId);
    _controllerFor(sessionId).add(null);
    _emitAllSessions();
  }

  @override
  Future<SignedInUser?> fetch({
    final String sessionId = SignedInUserRepository.defaultSessionId,
  }) async {
    return _sessions[sessionId];
  }

  @override
  Future<Map<String, SignedInUser?>> snapshot() async {
    return Map<String, SignedInUser?>.unmodifiable(_sessions);
  }

  @override
  Future<void> save(
    final SignedInUser user, {
    final String sessionId = SignedInUserRepository.defaultSessionId,
  }) async {
    _sessions[sessionId] = user;
    _controllerFor(sessionId).add(user);
    _emitAllSessions();
  }

  @override
  Stream<SignedInUser?> watch({
    final String sessionId = SignedInUserRepository.defaultSessionId,
  }) {
    final initialValue = _sessions.containsKey(sessionId)
        ? _sessions[sessionId]
        : null;
    final controller = _controllerFor(sessionId);
    return Stream<SignedInUser?>.multi((final emitter) {
      emitter.add(initialValue);
      final subscription = controller.stream.listen(
        emitter.add,
        onError: emitter.addError,
        onDone: emitter.close,
      );
      emitter.onCancel = () async {
        await subscription.cancel();
      };
    });
  }

  @override
  Stream<Map<String, SignedInUser?>> watchAll() {
    return Stream<Map<String, SignedInUser?>>.multi((final emitter) {
      emitter.add(Map<String, SignedInUser?>.unmodifiable(_sessions));
      final subscription = _allController.stream.listen(
        emitter.add,
        onError: emitter.addError,
        onDone: emitter.close,
      );
      emitter.onCancel = () async {
        await subscription.cancel();
      };
    });
  }

  StreamController<SignedInUser?> _controllerFor(final String sessionId) {
    return _sessionControllers.putIfAbsent(
      sessionId,
      StreamController<SignedInUser?>.broadcast,
    );
  }

  void _emitAllSessions() {
    _allController.add(Map<String, SignedInUser?>.unmodifiable(_sessions));
  }

  void dispose() {
    for (final controller in _sessionControllers.values) {
      unawaited(controller.close());
    }
    unawaited(_allController.close());
    _sessionControllers.clear();
    _sessions.clear();
  }
}
