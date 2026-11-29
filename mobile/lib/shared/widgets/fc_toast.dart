import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';

abstract final class FcToast {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? context.fcRed : context.fcPrimaryDeep,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiusTokens.md),
        ),
        content: Text(
          message,
          style: AppTextStyles.body(context, color: Colors.white),
        ),
      ),
    );
  }
}
