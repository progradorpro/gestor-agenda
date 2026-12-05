import 'package:equatable/equatable.dart';

/// Error controlado con un mensaje listo para mostrar al usuario.
sealed class Failure extends Equatable implements Exception {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];

  @override
  String toString() => message;
}

/// El servidor respondió con un error.
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// No se pudo contactar al servidor.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Sin conexión con el servidor. Revisa tu internet.',
  ]);
}

/// Los datos no cumplen una regla del negocio.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
