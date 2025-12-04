import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../i18n/translations.g.dart';

/// UI層で扱うロケール状態
final localeProvider = NotifierProvider.autoDispose<LocaleNotifier, AppLocale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<AppLocale> {
  @override
  AppLocale build() {
    return AppLocale.jaJp;
  }

  Future<void> setLocale(final AppLocale locale) async {
    state = locale;
    await LocaleSettings.setLocale(locale);
  }
}
