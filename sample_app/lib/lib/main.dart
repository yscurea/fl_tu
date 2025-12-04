import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'src/presentation/i18n/translations.g.dart';
import 'src/presentation/navigation/app_router.dart';
import 'src/presentation/notifier/common/application_name_provider.dart';
import 'src/presentation/notifier/common/messenger_key_provider.dart';
import 'src/presentation/notifier/settings/locale_provider.dart';
import 'src/presentation/theme/theme.dart';
import 'src/presentation/widget/builder.dart';

void main() {
  // riverpodを使うならProviderScopeでアプリ全体をラップ
  // slangによる多言語対応のためTranslationProviderでラップ
  runApp(ProviderScope(child: TranslationProvider(child: const MyApp())));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    return MaterialApp.router(
      title: ref.watch(applicationNameProvider),
      debugShowCheckedModeBanner: false,
      // Snackbarなどを表示するためのMessengerKeyを設定
      // これを使うことで、どこからでもSnackbarを表示できるようになる
      scaffoldMessengerKey: ref.watch(messengerKeyProvider),
      // slangを使ったlocaleによる言語切り替えなどのための設定
      locale: ref.watch(
        localeProvider.select((final val) => val.flutterLocale),
      ),
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // builderは、全てのwidgetの親に共通のWidgetを配置したいときに使える
      builder: (final context, final child) {
        return MyBuilder(child: child);
      },
      // テーマを切り替えるならriverpodで管理していると便利
      themeMode: ref.watch(themeModeProvider),
      theme: ref.watch(themeProvider),
      darkTheme: ref.watch(darkThemeProvider),
      // GoRouterを使ったルーティング設定, go_routerは公式で採用されたパッケージ
      // 他にもauto_routeなどの選択肢があるが、推奨はgo_router
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
