import 'package:material_ui/material_ui.dart';

/// Raw brand colors. The ONLY file in the app allowed to contain Color
/// literals. Widgets never import this: they use `context.colors`
/// (ColorScheme roles) or `context.appColors` (AppColors extension).
abstract final class AppPalette {
  static const seed = Color(0xFF3D5AFE);

  static const successLight = Color(0xFF2E7D32);
  static const onSuccessLight = Color(0xFFFFFFFF);
  static const successDark = Color(0xFF81C784);
  static const onSuccessDark = Color(0xFF003909);

  static const warningLight = Color(0xFFB26A00);
  static const onWarningLight = Color(0xFFFFFFFF);
  static const warningDark = Color(0xFFFFB74D);
  static const onWarningDark = Color(0xFF452B00);
}
