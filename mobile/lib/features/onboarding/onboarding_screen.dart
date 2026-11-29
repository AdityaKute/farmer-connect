import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/api/token_storage.dart';
import '../../core/auth/auth_store.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_buttons.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 7;

  final _nameCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _acresCtrl = TextEditingController();

  List<LocationOption> _locations = FarmerCatalog.fallbackLocations;
  int _step = 0;
  String? _selectedDistrict;
  String? _selectedTaluka;
  final Set<String> _selectedCrops = {};
  String? _selectedIrrigation;

  bool _submitting = false;
  String? _apiErrorText;

  @override
  void initState() {
    super.initState();
    final auth = AuthStore.instance;
    final user = auth.user;
    if (user != null) {
      final candidate = (user.fullName ?? user.name).trim();
      if (candidate.isNotEmpty && !candidate.startsWith('User ')) {
        _nameCtrl.text = candidate;
      }
      if (user.district != null && user.district!.trim().isNotEmpty) {
        _selectedDistrict = user.district!.trim();
      }
      if (user.taluka != null && user.taluka!.trim().isNotEmpty) {
        _selectedTaluka = user.taluka!.trim();
      }
      if (user.village != null && user.village!.trim().isNotEmpty) {
        _villageCtrl.text = user.village!.trim();
      }
      if (user.crops != null && user.crops!.trim().isNotEmpty) {
        for (final part in user.crops!.split(',')) {
          final cleaned = part.trim();
          if (cleaned.isNotEmpty) _selectedCrops.add(cleaned);
        }
      }
      if (user.landAcres != null) {
        _acresCtrl.text = user.landAcres!.toString();
      }
      if (user.irrigation != null && user.irrigation!.trim().isNotEmpty) {
        _selectedIrrigation = user.irrigation!.trim();
      }
    }
    _nameCtrl.addListener(_onInputChanged);
    _villageCtrl.addListener(_onInputChanged);
    _acresCtrl.addListener(_onInputChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AuthStore.instance.beginOnboardingWizard();
      }
    });
    _restoreSavedStep();
    _loadLocations();
  }

  void _onInputChanged() {
    if (mounted) {
      setState(() {
        if (_apiErrorText != null) _apiErrorText = null;
      });
    }
  }

  Future<void> _restoreSavedStep() async {
    final userId = AuthStore.instance.user?.id ?? '';
    if (userId.isEmpty) return;
    final saved = await TokenStorage.instance.readOnboardingStep(userId);
    if (saved != null && mounted) {
      setState(() {
        _step = saved.clamp(0, _totalSteps - 1);
      });
    }
  }

  Future<void> _loadLocations() async {
    try {
      final res =
          await DioClient.instance.dio.get<List<dynamic>>('/api/locations');
      final rows = res.data ?? const [];
      final parsed = rows
          .whereType<Map<String, dynamic>>()
          .map(
            (e) => LocationOption(
              district: (e['district'] ?? '').toString(),
              taluka: (e['taluka'] ?? '').toString(),
            ),
          )
          .where((e) => e.district.isNotEmpty && e.taluka.isNotEmpty)
          .toList();
      if (parsed.isNotEmpty && mounted) {
        setState(() {
          _locations = parsed;
        });
      }
    } catch (_) {
      // Offline resilient fallback stays active.
    }
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_onInputChanged);
    _villageCtrl.removeListener(_onInputChanged);
    _acresCtrl.removeListener(_onInputChanged);
    _nameCtrl.dispose();
    _villageCtrl.dispose();
    _acresCtrl.dispose();
    super.dispose();
  }

  List<String> get _districts =>
      _locations.map((e) => e.district).toSet().toList()..sort();

  List<String> get _talukasForDistrict {
    final dist = _selectedDistrict;
    if (dist == null || dist.isEmpty) return const [];
    return _locations
        .where((e) => e.district == dist)
        .map((e) => e.taluka)
        .toSet()
        .toList()
      ..sort();
  }

  double? get _parsedLandAcres {
    final normalized = toAsciiDigits(_acresCtrl.text.trim());
    if (normalized.isEmpty) return null;
    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite || parsed < 0 || parsed > 500) {
      return null;
    }
    return parsed;
  }

  bool get _isCurrentStepValid {
    return switch (_step) {
      0 => () {
          final len = _nameCtrl.text.trim().runes.length;
          return len >= 2 && len <= 80;
        }(),
      1 => _selectedDistrict != null && _selectedDistrict!.trim().isNotEmpty,
      2 => _selectedTaluka != null &&
          _talukasForDistrict.contains(_selectedTaluka),
      3 => () {
          final len = _villageCtrl.text.trim().runes.length;
          return len >= 1 && len <= 120;
        }(),
      4 => _selectedCrops.isNotEmpty,
      5 => _parsedLandAcres != null,
      6 =>
        _selectedIrrigation != null && _selectedIrrigation!.trim().isNotEmpty,
      _ => false,
    };
  }

  bool get _isOptionalStep => _step >= 4;

  Map<String, dynamic> _payloadForCurrentStep() {
    return switch (_step) {
      0 => {'fullName': _nameCtrl.text.trim()},
      1 => {'district': _selectedDistrict!.trim()},
      2 => {'taluka': _selectedTaluka!.trim()},
      3 => {'village': _villageCtrl.text.trim()},
      4 => {'crops': _selectedCrops.join(', ')},
      5 => {'landAcres': _parsedLandAcres!},
      6 => {'irrigation': _selectedIrrigation!.trim()},
      _ => const {},
    };
  }

  Future<void> _persistStepIndex(int nextStep) async {
    final uid = AuthStore.instance.user?.id ?? '';
    if (uid.isNotEmpty) {
      await TokenStorage.instance.saveOnboardingStep(uid, nextStep);
    }
  }

  Future<void> _submitStep() async {
    if (_submitting) return;
    if (!_isCurrentStepValid) {
      final (prompt, _) = _copyForStep(AppLocalizations.of(context));
      setState(() => _apiErrorText = prompt);
      return;
    }
    setState(() {
      _submitting = true;
      _apiErrorText = null;
    });

    try {
      final auth = AuthScope.of(context);
      await auth.patchProfileField(_payloadForCurrentStep());
      if (!mounted) return;
      await _advanceOrComplete(auth);
    } on ApiError catch (err) {
      if (!mounted) return;
      final isMarathi = AppSettingsScope.of(context).isMarathi;
      setState(() {
        _submitting = false;
        _apiErrorText = err.localizedMessage(isMarathi: isMarathi);
      });
    } finally {
      if (mounted && _submitting) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _skipOptionalStep() async {
    if (_submitting || !_isOptionalStep) return;
    final auth = AuthScope.of(context);
    setState(() {
      _submitting = true;
      _apiErrorText = null;
    });
    await _advanceOrComplete(auth);
  }

  Future<void> _advanceOrComplete(AuthStore auth) async {
    if (_step < _totalSteps - 1) {
      final next = _step + 1;
      await _persistStepIndex(next);
      if (!mounted) return;
      setState(() {
        _step = next;
        _submitting = false;
        _apiErrorText = null;
      });
      return;
    }

    // Ensure all 4 required fields actually completed on server before leaving.
    final user = auth.user;
    if (user != null && user.needsOnboarding) {
      final fallbackRequired = _firstMissingRequiredStep(user);
      await _persistStepIndex(fallbackRequired);
      if (!mounted) return;
      setState(() {
        _step = fallbackRequired;
        _submitting = false;
      });
      return;
    }

    await auth.finishOnboardingWizard();
    if (!mounted) return;
    context.go('/farmer/dashboard');
  }

  int _firstMissingRequiredStep(FarmerUser user) {
    final name = (user.fullName ?? user.name).trim();
    if (name.length < 2 || name.startsWith('User ')) return 0;
    if (user.district == null || user.district!.trim().isEmpty) return 1;
    if (user.taluka == null || user.taluka!.trim().isEmpty) return 2;
    return 3;
  }

  Future<void> _goBack() async {
    if (_submitting || _step == 0) return;
    final prev = _step - 1;
    await _persistStepIndex(prev);
    if (!mounted) return;
    setState(() {
      _step = prev;
      _apiErrorText = null;
    });
  }

  (String prompt, String why) _copyForStep(AppLocalizations l10n) {
    return switch (_step) {
      0 => (l10n.onboardingStep1Input, l10n.onboardingStep1Why),
      1 => (l10n.onboardingStep2Input, l10n.onboardingStep2Why),
      2 => (l10n.onboardingStep3Input, l10n.onboardingStep3Why),
      3 => (l10n.onboardingStep4Input, l10n.onboardingStep4Why),
      4 => (l10n.onboardingStep5Input, l10n.onboardingStep5Why),
      5 => (l10n.onboardingStep6Input, l10n.onboardingStep6Why),
      _ => (l10n.onboardingStep7Input, l10n.onboardingStep7Why),
    };
  }

  Widget _buildInput(
    BuildContext context,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    switch (_step) {
      case 0:
        return TextField(
          key: const Key('onboarding_name_field'),
          controller: _nameCtrl,
          enabled: !_submitting,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.onboardingStep1Hint,
          ),
        );
      case 1:
        return DropdownButtonFormField<String>(
          key: const Key('onboarding_district_field'),
          initialValue:
              _districts.contains(_selectedDistrict) ? _selectedDistrict : null,
          isExpanded: true,
          hint: Text(l10n.onboardingStep2Input),
          items: _districts
              .map(
                (d) => DropdownMenuItem(
                  value: d,
                  child: Text(
                    FarmerCatalog.districtLabel(d, isMarathi: isMarathi),
                  ),
                ),
              )
              .toList(),
          onChanged: _submitting
              ? null
              : (v) {
                  if (v == null) return;
                  setState(() {
                    if (v != _selectedDistrict) {
                      _selectedDistrict = v;
                      final validTalukas = _locations
                          .where((e) => e.district == v)
                          .map((e) => e.taluka)
                          .toSet();
                      if (!validTalukas.contains(_selectedTaluka)) {
                        _selectedTaluka = null;
                      }
                    }
                    _apiErrorText = null;
                  });
                },
        );
      case 2:
        final talukas = _talukasForDistrict;
        return DropdownButtonFormField<String>(
          key: const Key('onboarding_taluka_field'),
          initialValue:
              talukas.contains(_selectedTaluka) ? _selectedTaluka : null,
          isExpanded: true,
          hint: Text(l10n.onboardingStep3Input),
          items: talukas
              .map(
                (t) => DropdownMenuItem(
                  value: t,
                  child: Text(
                    FarmerCatalog.talukaLabel(t, isMarathi: isMarathi),
                  ),
                ),
              )
              .toList(),
          onChanged: _submitting
              ? null
              : (v) {
                  setState(() {
                    _selectedTaluka = v;
                    _apiErrorText = null;
                  });
                },
        );
      case 3:
        return TextField(
          key: const Key('onboarding_village_field'),
          controller: _villageCtrl,
          enabled: !_submitting,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.onboardingStep4Hint,
          ),
        );
      case 4:
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: FarmerCatalog.crops.map((crop) {
            final selected = _selectedCrops.contains(crop.apiValue);
            return FilterChip(
              label: Text(crop.label(isMarathi: isMarathi)),
              selected: selected,
              onSelected: _submitting
                  ? null
                  : (v) {
                      setState(() {
                        if (v) {
                          _selectedCrops.add(crop.apiValue);
                        } else {
                          _selectedCrops.remove(crop.apiValue);
                        }
                        _apiErrorText = null;
                      });
                    },
            );
          }).toList(),
        );
      case 5:
        final rawText = _acresCtrl.text.trim();
        final invalidMsg = rawText.isNotEmpty && _parsedLandAcres == null
            ? l10n.onboardingLandInvalid
            : null;
        return TextField(
          key: const Key('onboarding_acres_field'),
          controller: _acresCtrl,
          enabled: !_submitting,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9०-९.]')),
          ],
          decoration: InputDecoration(
            hintText: l10n.onboardingStep6Hint,
            errorText: invalidMsg,
          ),
        );
      default:
        return DropdownButtonFormField<String>(
          key: const Key('onboarding_irrigation_field'),
          initialValue: FarmerCatalog.irrigations
                  .any((e) => e.apiValue == _selectedIrrigation)
              ? _selectedIrrigation
              : null,
          isExpanded: true,
          hint: Text(l10n.onboardingStep7Input),
          items: FarmerCatalog.irrigations
              .map(
                (item) => DropdownMenuItem(
                  value: item.apiValue,
                  child: Text(item.label(isMarathi: isMarathi)),
                ),
              )
              .toList(),
          onChanged: _submitting
              ? null
              : (v) {
                  setState(() {
                    _selectedIrrigation = v;
                    _apiErrorText = null;
                  });
                },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final (prompt, why) = _copyForStep(l10n);
    final progressText =
        '${formatLocaleDigits(_step + 1, isMarathi: isMarathi)} / ${formatLocaleDigits(_totalSteps, isMarathi: isMarathi)}';

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: context.fcPrimaryDeep,
        body: Stack(
          children: [
            // Non-dismissible barrier ensures outside taps never dismiss onboarding dialogs.
            const ModalBarrier(
              dismissible: false,
              color: Colors.black45,
            ),
            SafeArea(
              child: Center(
                child: Dialog(
                  insetPadding: const EdgeInsets.all(AppSpacing.base),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadiusTokens.lg),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.registerTitle,
                                style: AppTextStyles.title(context),
                              ),
                            ),
                            AppSpacing.gapSm,
                            FcBadge(
                              key: const Key('onboarding_step_badge'),
                              label: progressText,
                              tone: FcBadgeTone.mint,
                            ),
                          ],
                        ),
                        AppSpacing.gapMd,
                        Text(
                          l10n.onboardingWhatWeNeed,
                          style: AppTextStyles.caption(
                            context,
                            color: context.fcPrimaryDeep,
                            weight: FontWeight.w700,
                          ),
                        ),
                        AppSpacing.gapXs,
                        Text(
                          prompt,
                          style: AppTextStyles.title(context),
                        ),
                        AppSpacing.gapMd,
                        Text(
                          l10n.onboardingWhyWeNeed,
                          style: AppTextStyles.caption(
                            context,
                            color: context.fcMuted,
                            weight: FontWeight.w700,
                          ),
                        ),
                        AppSpacing.gapXs,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: context.fcTintMint,
                            borderRadius:
                                BorderRadius.circular(AppRadiusTokens.sm),
                          ),
                          child: Text(
                            why,
                            style: AppTextStyles.body(context),
                          ),
                        ),
                        AppSpacing.gapBase,
                        _buildInput(context, l10n, isMarathi),
                        if (_apiErrorText != null) ...[
                          AppSpacing.gapSm,
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _apiErrorText!,
                              style: AppTextStyles.body(
                                context,
                                color: context.fcRed,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        AppSpacing.gapLg,
                        FcPrimaryButton(
                          key: const Key('onboarding_submit_button'),
                          label: l10n.onboardingSubmit,
                          loading: _submitting,
                          onPressed: (_submitting || !_isCurrentStepValid)
                              ? null
                              : _submitStep,
                        ),
                        if (_isOptionalStep || _step > 0) ...[
                          AppSpacing.gapSm,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (_step > 0)
                                FcGhostButton(
                                  key: const Key('onboarding_back_button'),
                                  label: l10n.backAction,
                                  onPressed: _submitting ? null : _goBack,
                                )
                              else
                                const SizedBox.shrink(),
                              if (_isOptionalStep)
                                FcGhostButton(
                                  key: const Key('onboarding_later_button'),
                                  label: l10n.onboardingLater,
                                  color: context.fcMuted,
                                  onPressed:
                                      _submitting ? null : _skipOptionalStep,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
