import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/auth/auth_store.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_bottom_sheet.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_input.dart';
import '../../shared/widgets/fc_toast.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _openEditSheet(FarmerUser user) async {
    final l10n = AppLocalizations.of(context);
    await showFcBottomSheet<void>(
      context: context,
      title: l10n.editProfile,
      builder: (_) => _ProfileEditSheet(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = AuthScope.of(context);
    final settings = AppSettingsScope.of(context);
    final user = auth.user;

    final isMarathi = settings.isMarathi;

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text(l10n.profileTitle, style: AppTextStyles.heading(context)),
        AppSpacing.gapMd,
        if (user != null)
          FcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: context.fcPrimaryDeep,
                      child: Text(
                        user.initials,
                        style: AppTextStyles.title(context, color: Colors.white),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName?.isNotEmpty == true
                                ? user.fullName!
                                : user.name,
                            style: AppTextStyles.title(context),
                          ),
                          Text(
                            '+${formatLocaleDigits('91', isMarathi: isMarathi)} ${formatLocaleDigits(user.mobile, isMarathi: isMarathi)}',
                            style: AppTextStyles.caption(
                              context,
                              color: context.fcMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FcBadge(
                      label: l10n.farmerRoleBadge,
                      tone: FcBadgeTone.mint,
                    ),
                  ],
                ),
                AppSpacing.gapMd,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    if (user.district != null)
                      FcBadge(
                        label: [
                          if (user.taluka != null && user.taluka!.isNotEmpty)
                            FarmerCatalog.talukaLabel(
                              user.taluka!,
                              isMarathi: isMarathi,
                            ),
                          FarmerCatalog.districtLabel(
                            user.district!,
                            isMarathi: isMarathi,
                          ),
                        ].join(', '),
                        tone: FcBadgeTone.blue,
                      ),
                    if (user.crops != null && user.crops!.isNotEmpty)
                      FcBadge(
                        label: FarmerCatalog.cropsDisplay(
                          user.crops!,
                          isMarathi: isMarathi,
                        ),
                        tone: FcBadgeTone.mint,
                      ),
                    if (user.landAcres != null)
                      FcBadge(
                        label: l10n.acresShort(
                          formatLocaleDigits(
                            user.landAcres!,
                            isMarathi: isMarathi,
                          ),
                        ),
                        tone: FcBadgeTone.amber,
                      ),
                    if (user.irrigation != null && user.irrigation!.isNotEmpty)
                      FcBadge(
                        label: FarmerCatalog.irrigationLabel(
                          user.irrigation!,
                          isMarathi: isMarathi,
                        ),
                        tone: FcBadgeTone.neutral,
                        icon: Icons.water_drop_outlined,
                      ),
                  ],
                ),
                AppSpacing.gapBase,
                FcSecondaryButton(
                  label: l10n.editProfile,
                  icon: Icons.edit_outlined,
                  onPressed: () => _openEditSheet(user),
                ),
              ],
            ),
          ),
        AppSpacing.gapLg,
        Text(l10n.settingsSection, style: AppTextStyles.title(context)),
        AppSpacing.gapSm,
        FcCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                minVerticalPadding: AppSpacing.md,
                leading: const Icon(Icons.translate_rounded),
                title: Text(l10n.languageSetting),
                subtitle: Text(
                  settings.isMarathi ? l10n.langMarathi : l10n.langEnglish,
                ),
                trailing: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'mr', label: Text(l10n.langShortMr)),
                    ButtonSegment(value: 'en', label: Text(l10n.langShortEn)),
                  ],
                  selected: {settings.locale.languageCode},
                  onSelectionChanged: (sel) => settings.setLocale(sel.first),
                ),
              ),
              Divider(height: 1, color: context.fcLine),
              SwitchListTile(
                key: const Key('reduced_motion_switch'),
                secondary: const Icon(Icons.motion_photos_off_outlined),
                title: Text(l10n.reducedMotionSetting),
                subtitle: Text(l10n.reducedMotionDesc),
                value: settings.reducedMotion,
                onChanged: (v) => settings.setReducedMotion(v),
              ),
              Divider(height: 1, color: context.fcLine),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l10n.notificationsTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/notifications'),
              ),
              Divider(height: 1, color: context.fcLine),
              ListTile(
                leading: const Icon(Icons.how_to_vote_outlined),
                title: Text(l10n.pollsTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/polls'),
              ),
              Divider(height: 1, color: context.fcLine),
              ListTile(
                leading: const Icon(Icons.volunteer_activism_outlined),
                title: Text(l10n.fundraisingTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/fundraising'),
              ),
            ],
          ),
        ),
        AppSpacing.gapLg,
        FcSecondaryButton(
          label: l10n.logoutAction,
          icon: Icons.logout_rounded,
          onPressed: () async {
            await auth.logout();
            if (context.mounted) context.go('/login');
          },
        ),
      ],
    );
  }
}

class _ProfileEditSheet extends StatefulWidget {
  const _ProfileEditSheet({required this.user});

  final FarmerUser user;

  @override
  State<_ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<_ProfileEditSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _talukaCtrl;
  late final TextEditingController _villageCtrl;
  late final TextEditingController _cropsCtrl;
  late final TextEditingController _acresCtrl;
  late final TextEditingController _irrigationCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.name);
    _districtCtrl = TextEditingController(text: widget.user.district ?? '');
    _talukaCtrl = TextEditingController(text: widget.user.taluka ?? '');
    _villageCtrl = TextEditingController(text: widget.user.village ?? '');
    _cropsCtrl = TextEditingController(text: widget.user.crops ?? '');
    _acresCtrl = TextEditingController(
      text: widget.user.landAcres?.toString() ?? '2.5',
    );
    _irrigationCtrl =
        TextEditingController(text: widget.user.irrigation ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _districtCtrl.dispose();
    _talukaCtrl.dispose();
    _villageCtrl.dispose();
    _cropsCtrl.dispose();
    _acresCtrl.dispose();
    _irrigationCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await AuthScope.of(context).updateProfile(
        name: _nameCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        taluka: _talukaCtrl.text.trim(),
        village: _villageCtrl.text.trim(),
        crops: _cropsCtrl.text.trim(),
        landAcres: double.tryParse(_acresCtrl.text.trim()),
        irrigation: _irrigationCtrl.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      FcToast.show(
        context,
        err.localizedMessage(isMarathi: AppSettingsScope.of(context).isMarathi),
        isError: true,
      );
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FcTextField(label: l10n.fullName, controller: _nameCtrl),
        AppSpacing.gapMd,
        FcTextField(label: l10n.district, controller: _districtCtrl),
        AppSpacing.gapMd,
        FcTextField(label: l10n.taluka, controller: _talukaCtrl),
        AppSpacing.gapMd,
        FcTextField(label: l10n.village, controller: _villageCtrl),
        AppSpacing.gapMd,
        FcTextField(label: l10n.selectCrops, controller: _cropsCtrl),
        AppSpacing.gapMd,
        FcTextField(
          label: l10n.landAcres,
          controller: _acresCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        AppSpacing.gapMd,
        FcTextField(label: l10n.irrigationType, controller: _irrigationCtrl),
        AppSpacing.gapBase,
        FcPrimaryButton(
          label: l10n.saveChanges,
          loading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
