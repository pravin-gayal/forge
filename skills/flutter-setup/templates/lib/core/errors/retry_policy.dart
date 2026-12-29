import 'package:app_name/core/errors/app_exception.dart';
import 'package:flutter_riverpod/misc.dart';

/// Riverpod 3 retries failed providers automatically. Only retry transient
/// failures; a 401 or validation error will not fix itself.
Duration? retryPolicy(int retryCount, Object error) {
  if (retryCount >= 3) return null;
  final cause = error is ProviderException ? error.exception : error;
  if (cause is AppException && cause is! NetworkException) return null;
  if (cause is Error) return null; // programming bug, never retry
  return Duration(milliseconds: 200 * (1 << retryCount));
}
