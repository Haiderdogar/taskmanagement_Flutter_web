class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? endpoint;

  ApiException({
    required this.message,
    this.statusCode,
    this.endpoint,
  });

  @override
  String toString() {
    return 'ApiException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
  }
}

class NetworkException extends ApiException {
  NetworkException({String? endpoint}) 
      : super(
          message: 'Network error. Please check your internet connection.',
          endpoint: endpoint,
        );
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({String? endpoint}) 
      : super(
          message: 'Unauthorized. Please log in again.',
          statusCode: 401,
          endpoint: endpoint,
        );
}

class ServerException extends ApiException {
  ServerException({String? endpoint}) 
      : super(
          message: 'Server error. Please try again later.',
          statusCode: 500,
          endpoint: endpoint,
        );
}
