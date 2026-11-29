import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/auth/auth_store.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/call_assistance_button.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';

class SupportRequestScreen extends StatefulWidget {
  const SupportRequestScreen({super.key});

  @override
  State<SupportRequestScreen> createState() => _SupportRequestScreenState();
}

class _SupportRequestScreenState extends State<SupportRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _category = 'account';
  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final user = AuthStore.instance.user;
    _nameController.text = user?.name ?? '';
    _mobileController.text = user?.mobile ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String? _validateLength(
    String? value, {
    required int min,
    required int max,
    required String error,
  }) {
    final length = (value ?? '').trim().runes.length;
    return length < min || length > max ? error : null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final response = await DioClient.instance.guard(
        () => DioClient.instance.dio.post<Map<String, dynamic>>(
          '/api/support/tickets',
          data: {
            'category': _category,
            'subject': _subjectController.text.trim(),
            'message': _messageController.text.trim(),
            'name': _nameController.text.trim(),
            'contact_mobile': _mobileController.text.trim(),
          },
        ),
      );
      final reference = response.data?['reference']?.toString().trim();
      if (reference == null || reference.isEmpty) {
        throw const ApiError(
          code: 'INVALID_RESPONSE',
          message: 'Support request response did not contain a reference.',
        );
      }
      if (!mounted) return;
      setState(() => _submitting = false);
      await showDialog<void>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(l10n.supportTicketSent),
            content: SelectableText('${l10n.supportReference}: $reference'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.closeAction),
              ),
            ],
          );
        },
      );
    } on ApiError catch (error) {
      if (!mounted) return;
      final isMarathi = AppSettingsScope.of(context).isMarathi;
      setState(() {
        _submitting = false;
        _submitError = error.code == 'RATE_LIMITED'
            ? AppLocalizations.of(context).supportRateLimited
            : error.localizedMessage(isMarathi: isMarathi);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return Scaffold(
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
              Text(
                l10n.supportSubtitle,
                style: AppTextStyles.body(context, color: context.fcMuted),
              ),
              AppSpacing.gapBase,
              FcCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.supportCategory),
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
                      controller: _nameController,
                      enabled: !_submitting,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(labelText: l10n.supportName),
                      validator: (value) => _validateLength(
                        value,
                        min: 2,
                        max: 80,
                        error: l10n.supportNameInvalid,
                      ),
                    ),
                    AppSpacing.gapMd,
                    TextFormField(
                      controller: _mobileController,
                      enabled: !_submitting,
                      keyboardType: TextInputType.phone,
                      inputFormatters: const [],
                      decoration:
                          InputDecoration(labelText: l10n.supportMobile),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (value) {
                        final mobile = (value ?? '').trim();
                        return RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile)
                            ? null
                            : l10n.supportMobileInvalid;
                      },
                    ),
                    AppSpacing.gapMd,
                    TextFormField(
                      controller: _subjectController,
                      enabled: !_submitting,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      decoration:
                          InputDecoration(labelText: l10n.supportSubject),
                      validator: (value) => _validateLength(
                        value,
                        min: 1,
                        max: 60,
                        error: l10n.supportSubjectInvalid,
                      ),
                    ),
                    AppSpacing.gapMd,
                    TextFormField(
                      controller: _messageController,
                      enabled: !_submitting,
                      minLines: 4,
                      maxLines: 8,
                      maxLength: 1000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration:
                          InputDecoration(labelText: l10n.supportMessage),
                      validator: (value) => _validateLength(
                        value,
                        min: 10,
                        max: 1000,
                        error: l10n.supportMessageInvalid,
                      ),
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
                      label: l10n.supportSubmit,
                      loading: _submitting,
                      icon: Icons.send_outlined,
                      onPressed: _submitting ? null : _submit,
                    ),
                  ],
                ),
              ),
              AppSpacing.gapBase,
              Text(
                l10n.supportCallPrompt,
                style: AppTextStyles.body(context),
              ),
              AppSpacing.gapSm,
              const CallAssistanceButton(),
            ],
          ),
        ),
      ),
    );
  }
}
