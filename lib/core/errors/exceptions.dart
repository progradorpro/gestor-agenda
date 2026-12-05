/// Excepciones técnicas que lanza la capa de datos.
/// El repositorio las convierte en [Failure] para la capa de presentación.
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException(this.message, {this.statusCode});

  @override
  String toString() => 'ServerException($statusCode): $message';
}

/// No hubo respuesta del servidor (sin internet, tiempo agotado, CORS...).
class NetworkException implements Exception {
  final String message;

  const NetworkException([this.message = 'No hay conexión con el servidor']);

  @override
  String toString() => 'NetworkException: $message';
}
