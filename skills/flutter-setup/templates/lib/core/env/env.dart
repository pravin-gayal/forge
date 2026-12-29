/// Compile-time config from `--dart-define-from-file=env/<flavor>.json`.
/// Never put secrets here: everything in the binary is readable.
abstract final class Env {
  static const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get isProd => flavor == 'prod';

  static void validate() {
    if (apiBaseUrl.isEmpty) {
      throw StateError(
        'API_BASE_URL missing. Run with --dart-define-from-file=env/dev.json',
      );
    }
  }
}
