import '../domain/entity/todo.dart';
import '../domain/repository/todo_repository.dart';

/// インフラ層が保持する擬似的なデータソース
///
/// - 本来はDBや外部APIを使いますが、学習用にメモリ上のMapで代替しています。
/// - ドメイン層・アプリケーション層はこの実装を知らず、
///   [TodoRepository]かQueryUseCaseの実装経由でアクセスします。
final Map<String, Todo> todoStorage = {};
