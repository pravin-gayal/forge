import 'package:app_name/core/theme/app_colors.dart';
import 'package:app_name/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Short, consistent access to design tokens and strings from any widget.
extension ContextX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
  AppLocalizations get l10n => AppLocalizations.of(this);
}
