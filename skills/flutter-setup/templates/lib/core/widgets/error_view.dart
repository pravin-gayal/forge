import 'package:app_name/core/errors/error_message.dart';
import 'package:app_name/core/extensions/context_x.dart';
import 'package:app_name/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Full-area error state with an optional retry. Use for failed screen loads;
/// use a SnackBar (via `ref.listen`) for failed actions.
class ErrorView extends StatelessWidget {
  const new({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            Icon(
              Icons.error_outline,
              size: AppSizes.iconLg,
              color: context.colors.error,
            ),
            Text(
              errorMessage(context.l10n, error),
              style: context.text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null)
              FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }
}
