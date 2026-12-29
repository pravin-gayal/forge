import 'package:app_name/core/errors/app_exception.dart';
import 'package:app_name/l10n/app_localizations.dart';
import 'package:flutter_riverpod/misc.dart';

/// Single place that turns any error into user-facing, localized text.
String errorMessage(AppLocalizations l10n, Object error) {
  // Riverpod 3 wraps errors read through `.future` or a failed dependency.
  final cause = error is ProviderException ? error.exception : error;
  return switch (cause) {
    NetworkException() => l10n.errorNetwork,
    UnauthorizedException() => l10n.errorUnauthorized,
    NotFoundException() => l10n.errorNotFound,
    ValidationException() => l10n.errorValidation,
    _ => l10n.errorGeneric,
  };
}
