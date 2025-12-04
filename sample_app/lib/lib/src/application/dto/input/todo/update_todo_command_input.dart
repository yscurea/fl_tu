import 'package:flutter/material.dart';

import '../../output/todo_detail.dart';

/// 既存TODOの編集内容をアプリケーション層からドメイン層へ渡すためのDTO。
///
/// - 画面で編集した結果（`TodoDetail`）を、ドメインエンティティへ変換する責務を持たせています。
/// - アプリケーション層では「何を更新したいのか」をDTOで表し、
///   ドメイン層は`Todo.restore`を使って完全なエンティティに再構築します。
@immutable
class UpdatedTodo {
  const UpdatedTodo._({
    required this.id,
    required this.title,
    required this.createdAt,
    this.description,
    this.dueDate,
    this.isCompleted,
  });

  /// 詳細画面用DTOから更新用DTOへ変換するためのファクトリ。
  factory UpdatedTodo.fromDetailDto(final TodoDetail todo) {
    return UpdatedTodo._(
      id: todo.id,
      title: todo.title,
      createdAt: todo.createdAt,
      description: todo.description,
      dueDate: todo.dueDate,
      isCompleted: todo.isCompleted,
    );
  }
  final String id;
  final String title;
  final DateTime createdAt;
  final bool? isCompleted;
  final String? description;
  final DateTime? dueDate;

  /// UI側で楽観的更新を行う際に便利な`copyWith`。
  UpdatedTodo copyWith({
    final String? title,
    final String? description,
    final DateTime? dueDate,
    final bool? isCompleted,
  }) {
    return UpdatedTodo._(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
