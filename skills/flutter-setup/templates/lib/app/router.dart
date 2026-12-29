import 'package:app_name/features/home/presentation/home_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Every route path lives here. Never write a path string anywhere else.
abstract final class AppRoutes {
  static const home = '/';
}

/// Created once. Do NOT `ref.watch` auth/session state in here: that rebuilds
/// the router and resets the navigation stack. For auth redirects pass a
/// `refreshListenable` and `ref.read` the session inside `redirect`.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
