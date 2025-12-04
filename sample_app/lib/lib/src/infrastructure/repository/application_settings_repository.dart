import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/entity/application_settings.dart';
import '../../domain/repository/application_settings_repository.dart';
import '../../domain/value_object/application_config.dart';

final _configs = <String, ApplicationConfig>{};

final applicationSettingsRepositoryProvider = Provider(
  (final ref) => ApplicationSettingsRepositoryImpl(),
);

/// アプリケーション設定リポジトリの抽象インターフェース。
class ApplicationSettingsRepositoryImpl
    implements ApplicationSettingsRepository {
  @override
  Future<void> delete(final String userId) async {
    _configs.remove(userId);
  }

  @override
  Future<ApplicationSettings?> load(final String userId) async {
    final config = _configs[userId];
    if (config == null) {
      return null;
    }
    return ApplicationSettings(userId: userId, config: config);
  }

  @override
  Future<void> save(final ApplicationSettings settings) async {
    _configs[settings.userId] = settings.config;
  }
}
