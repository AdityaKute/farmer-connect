import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/auth/auth_store.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';

class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  Future<void> _selectAndContinue(
    BuildContext context,
    String langCode,
  ) async {
    final settings = AppSettingsScope.of(context);
    await settings.setLocale(langCode, markSelected: true);
    if (!context.mounted) return;
    final auth = AuthScope.of(context);
    if (auth.isAuthenticated) {
      context.go('/farmer/dashboard');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppSettingsScope.of(context);
    final selectedCode = settings.locale.languageCode;

    return Scaffold(
      backgroundColor: context.fcBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSpacing.gapLg,
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadiusTokens.lg),
                  child: Image.asset(
                    'assets/icons/farmer-favicon.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: context.fcPrimaryDeep,
                        borderRadius: BorderRadius.circular(AppRadiusTokens.lg),
                      ),
                      child: const Icon(
                        Icons.agriculture_rounded,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                AppSpacing.gapBase,
                Text(
                  l10n.appTitle,
                  style: AppTextStyles.display(context),
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapSm,
                Text(
                  l10n.chooseLanguage,
                  style: AppTextStyles.heading(context),
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapXs,
                Text(
                  l10n.chooseLanguageSubtitle,
                  style: AppTextStyles.body(context, color: context.fcMuted),
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapXl,
                StaggeredReveal(
                  index: 0,
                  child: _LanguageOptionCard(
                    code: 'mr',
                    title: l10n.langMarathi,
                    subtitle: l10n.langMarathiDesc,
                    badge: l10n.defaultBadge,
                    selected: selectedCode == 'mr',
                    onTap: () => settings.setLocale('mr', markSelected: false),
                  ),
                ),
                AppSpacing.gapMd,
                StaggeredReveal(
                  index: 1,
                  child: _LanguageOptionCard(
                    code: 'en',
                    title: l10n.langEnglish,
                    subtitle: l10n.langEnglishDesc,
                    badge: l10n.langShortEn,
                    selected: selectedCode == 'en',
                    onTap: () => settings.setLocale('en', markSelected: false),
                  ),
                ),
                AppSpacing.gapXl,
                FcPrimaryButton(
                  label: l10n.continueAction,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => _selectAndContinue(context, selectedCode),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String title;
  final String subtitle;
  final String badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FcCard(
      onTap: onTap,
      backgroundColor: selected ? context.fcTintMint : context.fcSurface,
      borderColor: selected ? context.fcPrimary : context.fcLine,
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? context.fcPrimary : context.fcSurfaceMuted,
              borderRadius: BorderRadius.circular(AppRadiusTokens.md),
            ),
            child: Text(
              code == 'mr' ? 'म' : 'En',
              style: AppTextStyles.title(
                context,
                color: selected ? Colors.white : context.fcInk,
              ),
            ),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.title(context)),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(context, color: context.fcMuted),
                ),
              ],
            ),
          ),
          AppSpacing.gapSm,
          Icon(
            selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: selected ? context.fcPrimary : context.fcMuted,
            size: 24,
          ),
        ],
      ),
    );
  }
}
