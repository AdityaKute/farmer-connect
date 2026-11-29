import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import 'fc_buttons.dart';
import 'fc_card.dart';

class FcEmptyState extends StatelessWidget {
  const FcEmptyState({
    super.key,
    this.title,
    this.description,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String? title;
  final String? description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FcCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: context.fcTintMint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: context.fcPrimary),
          ),
          AppSpacing.gapMd,
          Text(
            title ?? l10n.emptyTitle,
            style: AppTextStyles.title(context),
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapXs,
          Text(
            description ?? l10n.emptyDesc,
            style: AppTextStyles.body(context, color: context.fcMuted),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            AppSpacing.gapBase,
            FcPrimaryButton(
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}
