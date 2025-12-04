import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// UIの見た目に関する設定
final themeModeProvider = Provider<ThemeMode>((final ref) {
  return ThemeMode.system;
});

/// ライトテーマの定義
final themeProvider = Provider<ThemeData>((final ref) {
  return ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
  );
});

/// ダークテーマの定義
final darkThemeProvider = Provider<ThemeData>((final ref) {
  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.green,
      brightness: Brightness.dark,
    ),
  );
});
