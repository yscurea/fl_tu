import '../entity/todo.dart';
import '../exception/network_exception.dart';
import '../exception/todo.dart';

/// DDDにおけるリポジトリの抽象。
///
/// - ドメイン層は永続化の詳細（DBやAPI）を知らない
/// - そのため、ドメイン側ではインターフェースだけを定義し、
///   インフラ層がこれを実装して具体的なデータ取得・保存を担う
/// - アプリケーション層はこのインターフェースにだけ依存することで、
///   データアクセスの実装が差し替え可能になる
///
/// 各メソッドのドキュメントには、
/// 想定されるドメイン例外も記載していると親切かつ実装時に役立つ
abstract class TodoRepository {
  /// 一覧取得
  ///
  /// - [NetworkException]を投げる可能性がある
  Future<List<Todo>> findAll();

  /// IDで検索
  ///
  /// - 存在しなければ[NotFoundException]を投げる
  /// - [NetworkException]も投げる可能性がある
  ///
  /// もし、存在しないことが普通にあり得る要件ならば
  /// nullableな型を返すようにして表現するのが親切
  Future<Todo> findById(final String id);

  /// 永続化
  ///
  /// - IDが一致しているものが存在しているなら
  ///   [AlreadyExistsException]
  /// - [NetworkException]も投げる可能性がある
  Future<Todo> create(final Todo todo);

  /// 永続化更新
  ///
  /// - 存在しなければ[NotFoundException]を投げる
  /// - [NetworkException]も投げる可能性がある
  Future<void> update(final Todo todo);

  /// IDで削除
  ///
  /// - 存在しない場合は[NotFoundException]を投げる\
  ///   今回の例を自分だけのTODOアプリだとしたら、
  ///   存在しなくなっているのはおかしい\
  ///   だから[NotFoundException]を投げる\
  ///   もし存在しないことが普通にあり得るならば
  ///   [NotFoundException]を投げない
  /// - [NetworkException]も投げる可能性がある
  Future<void> delete(final String id);
}
