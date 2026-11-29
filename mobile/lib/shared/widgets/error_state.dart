import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import 'fc_buttons.dart';
import 'fc_card.dart';

class FcErrorState extends StatelessWidget {
  const FcErrorState({
    super.key,
    required this.message,
    this.isOffline = false,
    this.onRetry,
  });

  final String message;
  final bool isOffline;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: FcCard(
        backgroundColor: isOffline ? context.fcTintAmber : context.fcTintRed,
        borderColor: isOffline ? context.fcAmberText.withValues(alpha: 0.3) : context.fcRed.withValues(alpha: 0.3),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOffline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              size: 36,
              color: isOffline ? context.fcAmberText : context.fcRed,
            ),
            AppSpacing.gapMd,
            Text(
              isOffline ? l10n.offlineTitle : l10n.errorGeneric,
              style: AppTextStyles.title(context),
              textAlign: TextAlign.center,
            ),
            AppSpacing.gapXs,
            Text(
              isOffline ? l10n.offlineDesc : message,
              style: AppTextStyles.body(context, color: context.fcMuted),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              AppSpacing.gapBase,
              FcPrimaryButton(
                label: l10n.retryAction,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
