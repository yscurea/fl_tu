import '../exception/network_exception.dart';
import '../exception/todo.dart';

/// ドメインサービス。
///
/// DDDにおけるドメインサービスとは、
/// エンティティやリポジトリだけでは表しにくい業務ルールを実装する
/// 例えば
/// - サーバー側に同じメールアドレスの人が存在するか問い合わせる
/// - 在庫数を確認する
///
/// リポジトリはエンティティの永続化なので、このような部分更新は
/// ドメインサービスで表すのが自然
/// 実際にはリポジトリに実装することもある
/// 今回は、単純に部分更新を行うだけなので、あまり複雑なロジックはありません。
abstract class TodoUpdateService {
  /// タイトルのみを更新
  ///
  /// - 対象が存在しなければ[NotFoundException]を投げる
  /// - [title]が不正な値の場合は[InvalidFieldException]
  /// - ネットワーク起因の失敗時には[NetworkException]を投げる
  Future<void> updateTitle({
    required final String todoId,
    required final String title,
  });

  /// 説明文のみを更新
  ///
  /// - 対象が存在しなければ[NotFoundException]を投げる
  /// - ネットワーク起因の失敗時には[NetworkException]を投げる
  Future<void> updateDescription({
    required final String todoId,
    final String? description,
  });

  /// 締切のみを更新
  ///
  /// - 対象が存在しなければ[NotFoundException]を投げる
  /// - ネットワーク起因の失敗時には[NetworkException]を投げる
  Future<void> updateDueDate({
    required final String todoId,
    final DateTime? dueDate,
  });

  /// 完了状態のみを更新
  ///
  /// - 対象が存在しなければ[NotFoundException]を投げる
  /// - ネットワーク起因の失敗時には[NetworkException]を投げる
  Future<void> updateCompletion({
    required final String todoId,
    required final bool isCompleted,
  });
}
