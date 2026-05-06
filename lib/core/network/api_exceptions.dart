class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException()
      : super(message: 'Sesion expirada. Inicia sesion nuevamente.', statusCode: 401);
}

class NetworkException extends ApiException {
  const NetworkException()
      : super(message: 'Sin conexion a internet. Verifica tu red.', statusCode: null);
}

class ServerException extends ApiException {
  const ServerException({String? message})
      : super(
          message: message ?? 'Error del servidor. Intenta mas tarde.',
          statusCode: 500,
        );
}

class ValidationException extends ApiException {
  final Map<String, List<String>>? errors;

  const ValidationException({String? message, this.errors})
      : super(
          message: message ?? 'Datos invalidos.',
          statusCode: 422,
        );
}
