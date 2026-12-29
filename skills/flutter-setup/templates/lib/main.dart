import 'dart:async';

import 'package:app_name/app/app.dart';
import 'package:app_name/core/env/env.dart';
import 'package:app_name/core/errors/crash_reporting_observer.dart';
import 'package:app_name/core/errors/retry_policy.dart';
import 'package:app_name/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.validate();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  await crashlytics.setCustomKey('flavor', Env.flavor);

  // In debug keep Flutter's default red-screen + console output.
  if (!kDebugMode) {
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashlytics.recordError(error, stack, fatal: true));
      return true;
    };
  }

  runApp(
    ProviderScope(
      retry: retryPolicy,
      observers: [CrashReportingObserver()],
      child: const App(),
    ),
  );
}
