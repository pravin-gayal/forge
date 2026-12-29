import 'package:app_name/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic colors that Material's ColorScheme has no role for.
/// Add a field here (plus light + dark values) instead of a literal in a
/// widget.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  static const light = AppColors(
    success: AppPalette.successLight,
    onSuccess: AppPalette.onSuccessLight,
    warning: AppPalette.warningLight,
    onWarning: AppPalette.onWarningLight,
  );

  static const dark = AppColors(
    success: AppPalette.successDark,
    onSuccess: AppPalette.onSuccessDark,
    warning: AppPalette.warningDark,
    onWarning: AppPalette.onWarningDark,
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
    );
  }
}
