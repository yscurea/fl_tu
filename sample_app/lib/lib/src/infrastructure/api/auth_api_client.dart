import 'dart:convert';
import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 実運用ではHTTPクライアントを用いてサーバーと通信する想定のAPIクライアント。
///
/// サンプルのため即値を返しますが、下記のように実装すれば
/// サーバーとやり取りするコードへ差し替えられます。
///
/// ```dart
/// final request = await _httpClient.postUrl(baseUri.resolve('/auth/login'));
/// request.headers.contentType = ContentType.json;
/// request.write(jsonEncode({'email': email, 'password': password}));
/// final response = await request.close();
/// ```
final authApiClientProvider = Provider<AuthApiClient>((final ref) {
  final client = AuthApiClient(baseUri: Uri.parse('https://api.example.com'));
  ref.onDispose(client.dispose);
  return client;
});

class AuthApiClient {
  AuthApiClient({required this.baseUri, final HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient();

  final Uri baseUri;
  final HttpClient _httpClient;

  Future<AuthApiResponse> signIn({
    required final String email,
    required final String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // NOTE: サンプルなので決め打ちの認証成功レスポンスを返します。
    // 実サービスでは上記コメントのようなHTTPリクエストを行い、
    // レスポンスJSONをdecodeして返却してください。
    return AuthApiResponse(
      userId: 'user-${email.hashCode}',
      email: email,
      displayName: 'Demo User',
      accessToken: base64Encode(utf8.encode('$email:$password')), // sample only
      refreshToken: base64Encode(
        utf8.encode('$password:$email'),
      ), // sample only
      tokenType: 'Bearer',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );
  }

  void dispose() {
    _httpClient.close(force: true);
  }
}

class AuthApiResponse {
  AuthApiResponse({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresAt,
  });

  factory AuthApiResponse.fromJson(final Map<String, dynamic> json) {
    return AuthApiResponse(
      userId: json['userId'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      tokenType: json['tokenType'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  final String userId;
  final String email;
  final String displayName;
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final DateTime expiresAt;
}

class AuthApiException implements Exception {
  const AuthApiException({required this.message});

  final String message;

  @override
  String toString() => 'AuthApiException($message)';
}
