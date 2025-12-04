import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:flutter/material.dart';

import '../../presentation/i18n/translations.g.dart';

/// ValueObjectの集合としてのアプリケーション設定
///
/// これもどれかが変わったら別物であるのでValueObject
@immutable
class ApplicationConfig {
  const ApplicationConfig({required this.themeMode, required this.locale});
  factory ApplicationConfig.fromJson(final Map<String, dynamic> json) {
    final themeModeString = json.getString(
      'themeMode',
      defaultValue: ThemeMode.system.name,
    );
    final localeString = json.getString(
      'locale',
      defaultValue: AppLocale.jaJp.languageTag,
    );
    return ApplicationConfig(
      themeMode: ThemeMode.values.firstWhere(
        (final mode) => mode.name == themeModeString,
        orElse: () => ThemeMode.system,
      ),
      locale: AppLocaleUtils.parse(localeString),
    );
  }
  final ThemeMode themeMode;
  final AppLocale locale;

  Map<String, dynamic> toJson() {
    return {'themeMode': themeMode.name, 'locale': locale.languageTag};
  }
}
