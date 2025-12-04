import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';

import '../../../common/util.dart';
import '../../../domain/entity/todo.dart';

/// 詳細画面用の詳細DTO。
///
/// - ドメインエンティティをそのままUIに晒すと、UI側で状態を勝手に改変できてしまいます。
/// - DTOを介して読み取り専用の形に変換することで、
///   「読み取り専用の投影」を提供するというDDDの考え方を体験できます。
@immutable
class TodoDetail {
  const TodoDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
  });

  /// ドメインエンティティからDTOへ変換するためのヘルパー。
  factory TodoDetail.fromEntity(final Todo todo) {
    return TodoDetail(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      dueDate: todo.dueDate,
      isCompleted: todo.isCompleted,
      createdAt: todo.createdAt,
      updatedAt: todo.updatedAt,
    );
  }
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  TodoDetail copyWith({
    final String? title,
    final Option<String?>? description,
    final Option<DateTime?>? dueDate,
    final bool? isCompleted,
    final DateTime? updatedAt,
  }) {
    return TodoDetail(
      id: id,
      createdAt: createdAt,
      title: title ?? this.title,
      description: description.getNewValue(this.description),
      dueDate: dueDate.getNewValue(this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
