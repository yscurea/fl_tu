import '../../domain/entity/application_settings.dart';

/// アプリケーション設定リポジトリの抽象インターフェース。
abstract class ApplicationSettingsRepository {
  Future<void> save(final ApplicationSettings settings);
  Future<void> delete(final String userId);
  Future<ApplicationSettings?> load(final String userId);
}
