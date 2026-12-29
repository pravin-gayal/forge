import 'package:dio/dio.dart';

/// The only error types the UI ever reasons about. Repositories translate
/// every low-level failure (Dio, platform, parsing) into one of these.
sealed class AppException implements Exception {
  const new();

  /// Whether this failure is a bug/outage worth a Crashlytics report.
  /// Expected failures (offline, 401, validation) are not reported.
  bool get shouldReport => false;
}

final class NetworkException extends AppException {
  const new();
}

final class RequestCancelledException extends AppException {
  const new();
}

final class UnauthorizedException extends AppException {
  const new();
}

final class NotFoundException extends AppException {
  const new();
}

final class ValidationException extends AppException {
  const new([this.serverMessage]);

  /// Raw server message, for logs only. Show localized text to users.
  final String? serverMessage;
}

final class ServerException extends AppException {
  const new(this.statusCode);

  final int? statusCode;

  @override
  bool get shouldReport => true;
}

final class UnexpectedException extends AppException {
  const new(this.cause);

  final Object cause;

  @override
  bool get shouldReport => true;
}

AppException mapDioException(DioException e) => switch (e.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.transformTimeout ||
  DioExceptionType.connectionError => const NetworkException(),
  DioExceptionType.cancel => const RequestCancelledException(),
  DioExceptionType.badResponse => switch (e.response?.statusCode) {
    401 || 403 => const UnauthorizedException(),
    404 => const NotFoundException(),
    400 || 409 || 422 => ValidationException(e.response?.statusMessage),
    final code => ServerException(code),
  },
  DioExceptionType.badCertificate ||
  DioExceptionType.unknown => UnexpectedException(e),
};
