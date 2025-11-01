abstract class AppException implements Exception {
  AppException({
    required this.message,
    this.details,
  });

  final String message;
  final Map<String, dynamic>? details;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException({
    required super.message,
    super.details,
  });
}

class ServerException extends AppException {
  ServerException({
    required super.message,
    super.details,
  });
}

class BadRequestException extends AppException {
  BadRequestException({
    required super.message,
    super.details,
  });
}

class NotFoundException extends AppException {
  NotFoundException({
    required super.message,
    super.details,
  });
}

class ValidationException extends AppException {
  ValidationException({
    required super.message,
    super.details,
  });
}

class CancelException extends AppException {
  CancelException({
    required super.message,
    super.details,
  });
}

class UnknownException extends AppException {
  UnknownException({
    required super.message,
    super.details,
  });
}
