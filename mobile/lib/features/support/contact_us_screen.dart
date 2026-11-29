import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/auth/auth_store.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/call_assistance_button.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String _category = 'account';
  bool _submitting = false;
  String? _submitError;
  bool _mobileReadOnly = false;
  int _messageLen = 0;

  @override
  void initState() {
    super.initState();
    final user = AuthStore.instance.user;
    if (user != null) {
      if (!user.name.startsWith('User ')) {
        _nameCtrl.text = user.name;
      }
      if (RegExp(r'^[6-9][0-9]{9}$').hasMatch(user.mobile)) {
        _mobileCtrl.text = user.mobile;
        _mobileReadOnly = true;
      }
    }
    _messageCtrl.addListener(_onMessageChanged);
  }

  void _onMessageChanged() {
    final len = _messageCtrl.text.trim().runes.length;
    if (len != _messageLen && mounted) {
      setState(() => _messageLen = len);
    }
  }

  @override
  void dispose() {
    _messageCtrl.removeListener(_onMessageChanged);
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n, String key) {
    return switch (key) {
      'account' => l10n.supportCategoryAccount,
      'prices' => l10n.supportCategoryPrices,
      'app' => l10n.supportCategoryApp,
      _ => l10n.supportCategoryOther,
    };
  }

  String _errorForApi(ApiError error, AppLocalizations l10n, bool isMarathi) {
    if (error.code == 'RATE_LIMITED') {
      return l10n.supportRateLimited;
    }
    if (error.fieldErrors.containsKey('name')) return l10n.supportNameInvalid;
    if (error.fieldErrors.containsKey('contact_mobile')) {
      return l10n.supportMobileInvalid;
    }
    if (error.fieldErrors.containsKey('message')) {
      return l10n.supportMessageInvalid;
    }
    return error.localizedMessage(isMarathi: isMarathi);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context);
    final enteredSubject = _subjectCtrl.text.trim();
    final subject = enteredSubject.isNotEmpty
        ? enteredSubject
        : _categoryLabel(l10n, _category);
    final safeSubject = subject.runes.length > 60
        ? String.fromCharCodes(subject.runes.take(60))
        : subject;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.post<Map<String, dynamic>>(
          '/api/support/tickets',
          data: {
            'category': _category,
            'subject': safeSubject,
            'message': _messageCtrl.text.trim(),
            'name': _nameCtrl.text.trim(),
            'contact_mobile': toAsciiDigits(_mobileCtrl.text.trim()),
          },
        ),
      );
      final reference = res.data?['reference']?.toString().trim();
      if (reference == null || reference.isEmpty) {
        throw const ApiError(
          code: 'INVALID_RESPONSE',
          message: 'Missing reference',
        );
      }
      if (!mounted) return;
      setState(() => _submitting = false);
      await showDialog<void>(
        context: context,
        builder: (ctx) {
          final dialogL10n = AppLocalizations.of(ctx);
          final referenceLine = '${dialogL10n.supportReference}: $reference';
          return AlertDialog(
            title: Text(dialogL10n.supportTicketSent),
            content: SelectableText(referenceLine),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(dialogL10n.closeAction),
              ),
            ],
          );
        },
      );
    } on ApiError catch (err) {
      if (!mounted) return;
      final isMarathi = AppSettingsScope.of(context).isMarathi;
      setState(() {
        _submitting = false;
        _submitError = _errorForApi(err, l10n, isMarathi);
      });
    } finally {
      if (mounted && _submitting) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final countText =
        '${formatLocaleDigits(_messageLen, isMarathi: isMarathi)} / ${formatLocaleDigits(1000, isMarathi: isMarathi)}';

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(
        title: Text(l10n.supportTitle),
        leading: IconButton(
          tooltip: l10n.backAction,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/login');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              FcCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.supportCallPrompt,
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
                    AppSpacing.gapMd,
                    const CallAssistanceButton(),
                  ],
                ),
              ),
              AppSpacing.gapBase,
              FcCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.supportSubtitle,
                      style:
                          AppTextStyles.body(context, color: context.fcMuted),
                    ),
                    AppSpacing.gapBase,
                    TextFormField(
                      key: const Key('contact_name_field'),
                      controller: _nameCtrl,
                      enabled: !_submitting,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(labelText: l10n.supportName),
                      validator: (v) {
                        final len = (v ?? '').trim().runes.length;
                        return len < 2 || len > 80
                            ? l10n.supportNameInvalid
                            : null;
                      },
                    ),
                    AppSpacing.gapMd,
                    TextFormField(
                      key: const Key('contact_mobile_field'),
                      controller: _mobileCtrl,
                      readOnly: _mobileReadOnly,
                      enabled: !_submitting,
                      keyboardType: TextInputType.phone,
                      decoration:
                          InputDecoration(labelText: l10n.supportMobile),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9०-९]'),
                        ),
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (v) {
                        final digits = toAsciiDigits((v ?? '').trim());
                        return RegExp(r'^[6-9][0-9]{9}$').hasMatch(digits)
                            ? null
                            : l10n.supportMobileInvalid;
                      },
                    ),
                    AppSpacing.gapMd,
                    DropdownButtonFormField<String>(
                      key: const Key('contact_category_field'),
                      initialValue: _category,
                      isExpanded: true,
                      decoration:
                          InputDecoration(labelText: l10n.supportCategory),
                      items: [
                        DropdownMenuItem(
                          value: 'account',
                          child: Text(l10n.supportCategoryAccount),
                        ),
                        DropdownMenuItem(
                          value: 'prices',
                          child: Text(l10n.supportCategoryPrices),
                        ),
                        DropdownMenuItem(
                          value: 'app',
                          child: Text(l10n.supportCategoryApp),
                        ),
                        DropdownMenuItem(
                          value: 'other',
                          child: Text(l10n.supportCategoryOther),
                        ),
                      ],
                      onChanged: _submitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _category = value);
                              }
                            },
                    ),
                    AppSpacing.gapMd,
                    TextFormField(
                      key: const Key('contact_subject_field'),
                      controller: _subjectCtrl,
                      enabled: !_submitting,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.supportSubject,
                        counterText: '',
                      ),
                    ),
                    AppSpacing.gapMd,
                    TextFormField(
                      key: const Key('contact_message_field'),
                      controller: _messageCtrl,
                      enabled: !_submitting,
                      minLines: 4,
                      maxLines: 8,
                      maxLength: 1000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.supportMessage,
                        counterText: countText,
                      ),
                      validator: (v) {
                        final len = (v ?? '').trim().runes.length;
                        return len < 10 || len > 1000
                            ? l10n.supportMessageInvalid
                            : null;
                      },
                    ),
                    if (_submitError != null) ...[
                      AppSpacing.gapSm,
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _submitError!,
                          style: AppTextStyles.body(
                            context,
                            color: context.fcRed,
                          ),
                        ),
                      ),
                    ],
                    AppSpacing.gapBase,
                    FcPrimaryButton(
                      key: const Key('contact_submit_button'),
                      label: l10n.supportSubmit,
                      loading: _submitting,
                      icon: Icons.send_outlined,
                      onPressed: _submitting ? null : _submit,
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
