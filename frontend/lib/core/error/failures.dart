import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure({
    required this.message,
    this.details,
  });

  final String message;
  final Map<String, dynamic>? details;

  @override
  List<Object?> get props => [message, details];

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.details,
  });
}

class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.details,
  });
}

class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.details,
  });
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({
    required super.message,
    super.details,
  });
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    required super.message,
    super.details,
  });
}
