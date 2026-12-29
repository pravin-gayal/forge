import 'package:app_name/core/env/env.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The one Dio instance. Auth: add a `QueuedInterceptor` that attaches the
/// token in `onRequest` and refreshes once on 401 (tokens live in
/// flutter_secure_storage, never SharedPreferences).
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      // The analyzer sees the define's '' default and calls this redundant.
      // It is not: `dart fix` would delete the real URL. Keep the ignore.
      // ignore: avoid_redundant_argument_values
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );
  if (kDebugMode) {
    // Bodies may hold personal data: never log them outside debug.
    dio.interceptors.add(LogInterceptor(requestBody: true));
  }
  ref.onDispose(dio.close);
  return dio;
});
