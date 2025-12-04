/// 同じIDのTODOが既に存在する場合のドメイン例外。
final class AlreadyExistsException implements Exception {
  const AlreadyExistsException();
}

/// 指定IDのTODOが見つからない場合のドメイン例外。
final class NotFoundException implements Exception {
  const NotFoundException();
}

final class InvalidFieldException implements Exception {
  const InvalidFieldException();
}
