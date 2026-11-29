import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/auth/auth_store.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_input.dart';
import '../../shared/widgets/fc_toast.dart';

class _LocationOption {
  const _LocationOption({required this.district, required this.taluka});
  final String district;
  final String taluka;
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, this.initialMobile});

  final String? initialMobile;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _acresCtrl = TextEditingController(text: '2.5');

  static const _fallbackLocations = [
    _LocationOption(district: 'Ahmednagar', taluka: 'Rahuri'),
    _LocationOption(district: 'Ahmednagar', taluka: 'Sangamner'),
    _LocationOption(district: 'Nashik', taluka: 'Niphad'),
    _LocationOption(district: 'Pune', taluka: 'Baramati'),
    _LocationOption(district: 'Latur', taluka: 'Ausa'),
  ];

  static const _cropChoices = [
    'सोयाबीन / Soybean',
    'कांदा / Onion',
    'कापूस / Cotton',
    'ऊस / Sugarcane',
    'तूर / Tur',
    'गहू / Wheat',
  ];

  static const _irrigationOptions = [
    'विहीर / Well',
    'ठिबक सिंचन / Drip',
    'कालवा / Canal',
    'पावसावर आधारित / Rainfed',
  ];

  List<_LocationOption> _locations = _fallbackLocations;
  String _selectedDistrict = 'Ahmednagar';
  String _selectedTaluka = 'Rahuri';
  String _selectedIrrigation = _irrigationOptions.first;
  final Set<String> _selectedCrops = {'सोयाबीन / Soybean', 'कांदा / Onion'};

  bool _submitting = false;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    final user = AuthStore.instance.user;
    _nameCtrl.text =
        user?.name.startsWith('User ') == false ? (user?.name ?? '') : '';
    _mobileCtrl.text = widget.initialMobile ?? user?.mobile ?? '';
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      final res =
          await DioClient.instance.dio.get<List<dynamic>>('/api/locations');
      final rows = res.data ?? const [];
      final parsed = rows
          .whereType<Map<String, dynamic>>()
          .map((e) => _LocationOption(
                district: (e['district'] ?? '').toString(),
                taluka: (e['taluka'] ?? '').toString(),
              ))
          .where((e) => e.district.isNotEmpty && e.taluka.isNotEmpty)
          .toList();
      if (parsed.isNotEmpty && mounted) {
        setState(() {
          _locations = parsed;
          _selectedDistrict = parsed.first.district;
          _selectedTaluka = parsed.first.taluka;
        });
      }
    } catch (_) {
      // Fallback dataset keeps registration resilient when offline.
    }
  }

  List<String> get _districts =>
      _locations.map((e) => e.district).toSet().toList()..sort();

  List<String> get _talukasForDistrict => _locations
      .where((e) => e.district == _selectedDistrict)
      .map((e) => e.taluka)
      .toSet()
      .toList()
    ..sort();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _villageCtrl.dispose();
    _acresCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final errors = <String, String>{};
    if (_nameCtrl.text.trim().isEmpty) {
      errors['name'] = AppLocalizations.of(context).fullName;
    }
    if (_villageCtrl.text.trim().isEmpty) {
      errors['village'] = AppLocalizations.of(context).village;
    }
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(_mobileCtrl.text.trim())) {
      errors['mobile'] = AppLocalizations.of(context).mobileInvalid;
    }
    if (errors.isNotEmpty) {
      setState(() => _fieldErrors = errors);
      return;
    }

    setState(() {
      _submitting = true;
      _fieldErrors = {};
    });

    try {
      final crops = _selectedCrops.map((c) => c.split(' / ').first).join(', ');
      final acres = double.tryParse(_acresCtrl.text.trim()) ?? 2.0;
      await AuthScope.of(context).registerFarmer(
        name: _nameCtrl.text.trim(),
        mobile: _mobileCtrl.text.trim(),
        district: _selectedDistrict,
        taluka: _selectedTaluka,
        village: _villageCtrl.text.trim(),
        crops: crops,
        landAcres: acres,
        irrigation: _selectedIrrigation.split(' / ').first,
      );
      if (!mounted) return;
      context.go('/farmer/dashboard');
    } on ApiError catch (err) {
      if (!mounted) return;
      final isMarathi = AppSettingsScope.of(context).isMarathi;
      setState(() {
        _submitting = false;
        _fieldErrors = err.fieldErrors;
      });
      FcToast.show(
        context,
        err.localizedMessage(isMarathi: isMarathi),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      FcToast.show(context, AppLocalizations.of(context).errorGeneric,
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final talukas = _talukasForDistrict;
    final activeTaluka = talukas.contains(_selectedTaluka)
        ? _selectedTaluka
        : (talukas.isNotEmpty ? talukas.first : _selectedTaluka);

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(title: Text(l10n.registerTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.registerSubtitle,
                style: AppTextStyles.body(context, color: context.fcMuted),
              ),
              AppSpacing.gapBase,
              FcCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FcTextField(
                      label: l10n.fullName,
                      controller: _nameCtrl,
                      errorText: _fieldErrors['name'],
                    ),
                    AppSpacing.gapMd,
                    FcTextField(
                      label: l10n.mobileLabel,
                      controller: _mobileCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      errorText: _fieldErrors['mobile'],
                    ),
                    AppSpacing.gapMd,
                    FcDropdownField<String>(
                      label: l10n.district,
                      value: _selectedDistrict,
                      items: _districts
                          .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedDistrict = value;
                          final next = _talukasForDistrict;
                          if (next.isNotEmpty) _selectedTaluka = next.first;
                        });
                      },
                    ),
                    AppSpacing.gapMd,
                    FcDropdownField<String>(
                      label: l10n.taluka,
                      value: activeTaluka,
                      items: talukas
                          .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedTaluka = value);
                        }
                      },
                    ),
                    AppSpacing.gapMd,
                    FcTextField(
                      label: l10n.village,
                      controller: _villageCtrl,
                      errorText: _fieldErrors['village'],
                    ),
                    AppSpacing.gapMd,
                    FcTextField(
                      label: l10n.landAcres,
                      controller: _acresCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    AppSpacing.gapMd,
                    FcDropdownField<String>(
                      label: l10n.irrigationType,
                      value: _selectedIrrigation,
                      items: _irrigationOptions
                          .map(
                              (i) => DropdownMenuItem(value: i, child: Text(i)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedIrrigation = v);
                      },
                    ),
                    AppSpacing.gapBase,
                    Text(
                      l10n.selectCrops,
                      style: AppTextStyles.caption(
                        context,
                        color: context.fcInk,
                        weight: FontWeight.w700,
                      ),
                    ),
                    AppSpacing.gapSm,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _cropChoices.map((crop) {
                        final selected = _selectedCrops.contains(crop);
                        return FilterChip(
                          label: Text(crop),
                          selected: selected,
                          onSelected: (checked) {
                            setState(() {
                              if (checked) {
                                _selectedCrops.add(crop);
                              } else if (_selectedCrops.length > 1) {
                                _selectedCrops.remove(crop);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    AppSpacing.gapLg,
                    FcPrimaryButton(
                      label: l10n.saveAndContinue,
                      loading: _submitting,
                      icon: Icons.check_rounded,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
