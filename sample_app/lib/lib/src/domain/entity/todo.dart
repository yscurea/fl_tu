import 'package:uuid/uuid.dart';

/// ドメイン層の「TODO」エンティティ。
///
/// - 概念と振る舞いをひとまとめにした「エンティティ」を定義
/// - このクラスはTODOという業務上の概念を表し、
///   タイトルや締切、完了状態といった属性を保持する
/// - 不変条件（タイトルを更新したら更新日時も変える等）を内部で守ることで、
///   アプリケーション層やUI層が直接状態を壊さないようにする
class Todo {
  Todo._({
    required this.id,
    required final String title,
    required final DateTime createdAt,
    final bool isCompleted = false,
    final String? description,
    final DateTime? dueDate,
    final DateTime? updatedAt,
  }) : _title = title,
       _description = description,
       _dueDate = dueDate,
       _isCompleted = isCompleted,
       _createdAt = createdAt,
       _updatedAt = updatedAt ?? createdAt;

  /// 新規作成用ファクトリ。
  ///
  /// アプリケーション層から受け取った入力値を、ドメインエンティティに変換するエントリポイントです。
  /// ここでID発行や作成日時の決定など、ドメイン側で責務を負う処理を行います。
  factory Todo.create({
    required final String title,
    required final String? description,
    required final DateTime? dueDate,
  }) {
    final id = const Uuid().v4();
    final now = DateTime.now();
    return Todo._(
      id: id,
      createdAt: now,
      title: title,
      description: description,
      dueDate: dueDate,
    );
  }

  /// ID
  ///
  /// 単純なgetterとsetterを用意するだけならpublicにする
  final String id;

  /// 作成日時
  ///
  /// 最初に作成するときにのみ設定され、以降変更されないためfinal
  final DateTime _createdAt;

  String _title;
  String? _description;
  DateTime? _dueDate;
  bool _isCompleted;
  DateTime _updatedAt;

  /// タイトル
  ///
  /// 外部から直接書き換えられないようにしつつ、
  /// セッター経由でのみ更新できるようにします。
  ///
  /// タイトルなどフィールドが更新されるときは、その時の日時で
  /// [updatedAt]も更新することで、変更が加えられたときに
  /// いつ変更したかの更新し忘れがなくなります
  String get title => _title;
  set title(final String value) {
    _title = value;
    _updatedAt = DateTime.now();
  }

  /// 説明文
  String? get description => _description;
  set description(final String? value) {
    _description = value;
    _updatedAt = DateTime.now();
  }

  /// 締切
  DateTime? get dueDate => _dueDate;
  set dueDate(final DateTime? value) {
    _dueDate = value;
    _updatedAt = DateTime.now();
  }

  /// 完了状態とその切り替え方法
  bool get isCompleted => _isCompleted;
  void toggleCompletion() {
    _isCompleted = !isCompleted;
    _updatedAt = DateTime.now();
  }

  /// 最終更新日時
  ///
  /// エンティティ内部でのみ書き換えるため、getterのみ公開
  DateTime get updatedAt => _updatedAt;

  /// 作成日時
  ///
  /// 最初に作成するときにのみ設定され、以降変更されないためgetterのみ公開
  DateTime get createdAt => _createdAt;
}
