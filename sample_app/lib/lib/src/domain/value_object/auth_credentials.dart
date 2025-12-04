import 'package:meta/meta.dart';

/// 認証情報を表すValueObject。
///
/// - 値の集合が同じなら同一とみなすためValueObjectとして扱います。
/// - 認証トークンは必ず有効期限とトークン種別をセットで扱うことで、
///   アプリケーション層がヘッダー生成を都度実装しなくて済むようにします。
@immutable
class AuthCredentials {
  const AuthCredentials({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresAt,
  });

  factory AuthCredentials.fromJson(final Map<String, dynamic> json) {
    return AuthCredentials(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      tokenType: json['tokenType'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Authorizationヘッダーの生文字列。
  String get authorizationHeaderValue => '$tokenType $accessToken';

  AuthCredentials copyWith({
    final String? accessToken,
    final String? refreshToken,
    final String? tokenType,
    final DateTime? expiresAt,
  }) {
    return AuthCredentials(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      tokenType: tokenType ?? this.tokenType,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'tokenType': tokenType,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}
