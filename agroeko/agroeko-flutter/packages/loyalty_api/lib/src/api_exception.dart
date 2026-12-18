/// Ошибка обращения к API.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Сервер недоступен или не ответил.
final class ApiUnavailableException extends ApiException {
  const ApiUnavailableException(super.message);
}

/// Запрошенной сущности нет.
final class ApiNotFoundException extends ApiException {
  const ApiNotFoundException(super.message);
}

/// Ответ не соответствует контракту.
final class ApiFormatException extends ApiException {
  const ApiFormatException(super.message);
}
