// presentation/state/**/*.dart
// このフォルダではプレゼンテーション層でのみ使用するような状態を定義する

import 'package:flutter/material.dart';

enum NotificationCategory {
  success,
  error;

  Color get color {
    switch (this) {
      case success:
        return Colors.green;
      case error:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case success:
        return Icons.check;
      case error:
        return Icons.error;
    }
  }
}
