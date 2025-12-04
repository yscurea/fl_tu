import 'package:flutter/material.dart';

import '../../../domain/entity/todo.dart';

/// 一覧画面用のDTO
///
/// 不要な情報をプレゼンテーション層に渡さないように、
/// 一部のフィールドだけを抽出する
///
/// もし、一覧表示画面で表示する情報が変わったときは、ここを変えて
/// ドメイン層は変更しないようにする
@immutable
class TodoSummary {
  const TodoSummary({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.isCompleted,
  });

  /// ドメインエンティティを一覧用DTOへ変換します。
  factory TodoSummary.fromDomainEntity(final Todo entity) {
    return TodoSummary(
      id: entity.id,
      title: entity.title,
      dueDate: entity.dueDate,
      isCompleted: entity.isCompleted,
    );
  }
  final String id;
  final String title;
  final DateTime? dueDate;
  final bool isCompleted;

  /// Riverpodの楽観的更新で利用するための`copyWith`。
  TodoSummary copyWith({
    final String? id,
    final String? title,
    final DateTime? dueDate,
    final bool? isCompleted,
  }) {
    return TodoSummary(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
