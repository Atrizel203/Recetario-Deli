class ServerException implements Exception {
  final String message;
  ServerException([this.message = "Error en el servidor"]);
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = "Error de red"]);
}

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException([this.message = "No autorizado"]);
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException([this.message = "Recurso no encontrado"]);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = "Error de caché"]);
}