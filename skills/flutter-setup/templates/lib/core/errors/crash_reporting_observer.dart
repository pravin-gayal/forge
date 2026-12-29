import 'dart:async';

import 'package:app_name/core/errors/app_exception.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Reports unexpected provider failures as non-fatal Crashlytics errors.
final class CrashReportingObserver extends ProviderObserver {
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    final cause = error is ProviderException ? error.exception : error;
    if (cause is AppException && !cause.shouldReport) return;
    unawaited(
      FirebaseCrashlytics.instance.recordError(
        cause,
        stackTrace,
        reason: 'Provider failed: ${context.provider}',
      ),
    );
  }
}
