import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object> get props => [message];

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class ConnectionFailure extends Failure {
  const ConnectionFailure(super.message);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
// Validation failures
class InvalidParamsFailure extends Failure {
  const InvalidParamsFailure(super.message);
}

// Authentication failures
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

// Permission failures
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}