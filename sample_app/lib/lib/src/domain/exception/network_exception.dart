/// ネットワーク通信が原因でリポジトリ操作に失敗した場合の例外。
sealed class NetworkException implements Exception {
  const NetworkException();
}

class InternalServerErrorException extends NetworkException {
  const InternalServerErrorException();
}

class NetworkTimeoutException extends NetworkException {
  const NetworkTimeoutException();
}

class NetworkUnavailableException extends NetworkException {
  const NetworkUnavailableException();
}
