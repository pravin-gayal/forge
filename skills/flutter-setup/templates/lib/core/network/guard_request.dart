import 'package:app_name/core/errors/app_exception.dart';
import 'package:dio/dio.dart';

/// Wrap every Dio call in a repository with this. Callers only ever see
/// [AppException]; the original stack trace is preserved.
Future<T> guardRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e, st) {
    Error.throwWithStackTrace(mapDioException(e), st);
  } on FormatException catch (e, st) {
    Error.throwWithStackTrace(UnexpectedException(e), st);
    // A server/contract mismatch in fromJson surfaces as a TypeError.
    // ignore: avoid_catching_errors
  } on TypeError catch (e, st) {
    Error.throwWithStackTrace(UnexpectedException(e), st);
  }
}
