import 'dart:convert';
import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/exception/auth.dart';
import '../../domain/repository/signed_in_user_repository.dart';
import '../repository/signed_in_user_repository.dart';

final authenticatedHttpClientBySessionProvider =
    Provider.family<AuthenticatedHttpClient, String>((
      final ref,
      final sessionId,
    ) {
      final client = AuthenticatedHttpClient(
        baseUri: Uri.parse('https://api.example.com'),
        repository: ref.read(signedInUserRepositoryProvider),
        sessionId: sessionId,
      );
      ref.onDispose(client.dispose);
      return client;
    });

final authenticatedHttpClientProvider = Provider<AuthenticatedHttpClient>(
  (final ref) => ref.watch(
    authenticatedHttpClientBySessionProvider(
      SignedInUserRepository.defaultSessionId,
    ),
  ),
);

/// 認証ヘッダーを自動的に付与するHTTPクライアントの薄いラッパー。
///
/// - リポジトリからサインイン済みユーザーを取得
/// - AccessTokenをAuthorizationヘッダーに設定
/// - APIにPOST/GETを送る
///
/// 実際のアプリではこのクライアントをベースに、TodoAPIやSettingAPIを構築します。
class AuthenticatedHttpClient {
  AuthenticatedHttpClient({
    required this.baseUri,
    required final SignedInUserRepository repository,
    this.sessionId = SignedInUserRepository.defaultSessionId,
    final HttpClient? httpClient,
  }) : _repository = repository,
       _httpClient = httpClient ?? HttpClient();

  final Uri baseUri;
  final SignedInUserRepository _repository;
  final String sessionId;
  final HttpClient _httpClient;

  Future<HttpClientResponse> get({required final String path}) async {
    final user = await _repository.fetch(sessionId: sessionId);
    if (user == null) {
      throw const NotSignedInException();
    }
    final request = await _httpClient.getUrl(baseUri.resolve(path));
    request.headers.set(
      HttpHeaders.authorizationHeader,
      user.credentials.authorizationHeaderValue,
    );
    return request.close();
  }

  Future<HttpClientResponse> postJson({
    required final String path,
    final Map<String, dynamic>? body,
  }) async {
    final user = await _repository.fetch(sessionId: sessionId);
    if (user == null) {
      throw const NotSignedInException();
    }
    final request = await _httpClient.postUrl(baseUri.resolve(path));
    request.headers.contentType = ContentType.json;
    request.headers.set(
      HttpHeaders.authorizationHeader,
      user.credentials.authorizationHeaderValue,
    );
    request.write(jsonEncode(body ?? <String, dynamic>{}));
    return request.close();
  }

  void dispose() {
    _httpClient.close(force: true);
  }
}
