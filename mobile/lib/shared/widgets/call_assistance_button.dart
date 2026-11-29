import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/design/tokens.g.dart';
import '../../core/l10n/app_localizations.dart';

class CallAssistanceButton extends StatelessWidget {
  const CallAssistanceButton({super.key});

  static const _supportPhone = '+919326385515';

  Future<void> _call(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      if (await launchUrl(Uri(scheme: 'tel', path: _supportPhone)) ||
          !context.mounted) {
        return;
      }
    } on PlatformException {
      if (!context.mounted) return;
    } on MissingPluginException {
      if (!context.mounted) return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.supportCallUnavailable),
        action: SnackBarAction(
          label: l10n.copyNumber,
          onPressed: () {
            Clipboard.setData(const ClipboardData(text: _supportPhone));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        SizedBox(
          height: AppSpacingTokens.minTouchTarget,
          child: FilledButton.icon(
            onPressed: () => _call(context),
            icon: const Icon(
              Icons.call_outlined,
              color: AppColorTokens.amber,
            ),
            label: Text(l10n.supportCallNow),
            style: FilledButton.styleFrom(
              backgroundColor: AppColorTokens.green800,
              foregroundColor: Colors.white,
              minimumSize: const Size(48, AppSpacingTokens.minTouchTarget),
            ),
          ),
        ),
        Text(
          l10n.supportPhoneDisplay,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
