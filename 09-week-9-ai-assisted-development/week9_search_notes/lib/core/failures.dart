sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalFailure extends Failure {
  const LocalFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class AppException implements Exception {
  const AppException(this.failure);

  final Failure failure;

  @override
  String toString() => failure.message;
}
