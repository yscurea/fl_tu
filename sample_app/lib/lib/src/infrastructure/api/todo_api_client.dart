import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/entity/todo.dart';
import '../../domain/repository/signed_in_user_repository.dart';
import 'authenticated_http_client.dart';

final todoApiClientBySessionProvider = Provider.family<TodoApiClient, String>((
  final ref,
  final sessionId,
) {
  return TodoApiClient(
    httpClient: ref.watch(authenticatedHttpClientBySessionProvider(sessionId)),
  );
});

final todoApiClientProvider = Provider<TodoApiClient>((final ref) {
  return ref.watch(
    todoApiClientBySessionProvider(SignedInUserRepository.defaultSessionId),
  );
});

/// AuthenticatedHttpClientを使ってヘッダーにTokenを付けた状態で
/// TodoAPIへアクセスするサンプル実装。
class TodoApiClient {
  TodoApiClient({required final AuthenticatedHttpClient httpClient})
    : _httpClient = httpClient;

  final AuthenticatedHttpClient _httpClient;

  /// サーバーに同期するイメージのメソッド。
  Future<void> syncTodo(final Todo todo) async {
    final response = await _httpClient.postJson(
      path: '/todos',
      body: <String, dynamic>{
        'id': todo.id,
        'title': todo.title,
        'description': todo.description,
        'dueDate': todo.dueDate?.toIso8601String(),
        'isCompleted': todo.isCompleted,
      },
    );

    /// 実際にはstatusCodeをチェックしてエラー処理を行う。
    if (response.statusCode >= 400) {
      final body = await response.transform(utf8.decoder).join();
      throw TodoApiException(message: body);
    }
  }
}

class TodoApiException implements Exception {
  const TodoApiException({required this.message});
  final String message;
}
