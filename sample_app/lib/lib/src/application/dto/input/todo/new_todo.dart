import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../common/util.dart';

/// アプリケーション層がUIから受け取る作成コマンドの入力モデル。
///
/// - DTO（Data Transfer Object）はドメインエンティティと異なり、
///   フォームの入力値など生データを保持します。
/// - バリデーションロジックをここにまとめることで、
///   ドメイン層に不正な値が届く前に弾くことができます。
///   当然サーバー側でも同様のバリデーションを行う必要があります。
@immutable
class NewTodo {
  const NewTodo({required this.title, this.description, this.dueDate});
  factory NewTodo.empty() {
    return const NewTodo(title: '');
  }
  final String title;
  final String? description;
  final DateTime? dueDate;

  NewTodo copyWith({
    final String? title,
    final Option<String?>? description,
    final Option<DateTime?>? dueDate,
  }) {
    return NewTodo(
      title: title ?? this.title,
      description: description.getNewValue(this.description),
      dueDate: dueDate.getNewValue(this.dueDate),
    );
  }
}
