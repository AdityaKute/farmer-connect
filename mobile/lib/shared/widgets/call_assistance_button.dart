import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/support.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';

class CallAssistanceButton extends StatelessWidget {
  const CallAssistanceButton({super.key});

  Future<void> _call(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final displayNumber = formatSupportPhoneDisplay(isMarathi: isMarathi);

    bool launched = false;
    try {
      launched = await launchUrl(Uri(scheme: 'tel', path: SUPPORT_PHONE_E164));
    } on PlatformException {
      launched = false;
    } on MissingPluginException {
      launched = false;
    }
    if (launched || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.supportCallUnavailable(displayNumber)),
        action: SnackBarAction(
          label: l10n.copyNumber,
          onPressed: () {
            Clipboard.setData(const ClipboardData(text: SUPPORT_PHONE_E164));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final displayNumber = formatSupportPhoneDisplay(isMarathi: isMarathi);

    final button = Semantics(
      label: l10n.supportCallSemantics,
      button: true,
      child: FilledButton.icon(
        key: const Key('call_assistance_button'),
        onPressed: () => _call(context),
        icon: const Icon(
          Icons.phone,
          color: AppColorTokens.amber,
          size: 22,
        ),
        label: Text(
          l10n.supportCallNow,
          style: AppTextStyles.title(context, color: Colors.white),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: AppColorTokens.green800,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhoneWidth = constraints.maxWidth < 520;
        if (isPhoneWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: double.infinity, child: button),
              AppSpacing.gapXs,
              Text(
                displayNumber,
                style: AppTextStyles.body(
                  context,
                  color: context.fcPrimaryDeep,
                  weight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button,
            AppSpacing.gapMd,
            Text(
              displayNumber,
              style: AppTextStyles.body(
                context,
                color: context.fcPrimaryDeep,
                weight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }
}
