import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../shared/widgets/fc_card.dart';

class NeedHelpCard extends StatelessWidget {
  const NeedHelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FcCard(
      key: const Key('need_help_card'),
      backgroundColor: context.fcTintMint,
      borderColor: context.fcPrimary.withValues(alpha: 0.25),
      onTap: () => context.push('/contact'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColorTokens.green800,
              borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppColorTokens.amber,
            ),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.needHelpTitle,
                  style: AppTextStyles.title(context),
                ),
                AppSpacing.gapXs,
                Text(
                  l10n.needHelpSubtitle,
                  style: AppTextStyles.caption(
                    context,
                    color: context.fcMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.fcPrimaryDeep,
          ),
        ],
      ),
    );
  }
}
