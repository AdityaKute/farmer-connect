import 'dart:async';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/auth/auth_store.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_input.dart';
import '../../shared/widgets/fc_toast.dart';
import '../../shared/widgets/call_assistance_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobileCtrl = TextEditingController();
  final List<TextEditingController> _otpCtrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocus = List.generate(6, (_) => FocusNode());

  bool _otpStep = false;
  bool _loading = false;
  bool _suspended = false;
  String? _errorText;
  String? _suspendedReason;
  String? _devOtpHint;
  int _resendSeconds = 0;
  Timer? _countdownTimer;

  static final _mobileRegex = RegExp(r'^[6-9][0-9]{9}$');

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _mobileCtrl.dispose();
    for (final c in _otpCtrls) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  String get _enteredOtp => _otpCtrls.map((c) => c.text.trim()).join();

  void _startResendCountdown() {
    _countdownTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  String? _resolveSuspensionReason(BuildContext context, ApiError err) {
    final raw = err.reason?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.toLowerCase() == 'role removed') {
      return AppLocalizations.of(context).suspendedReasonRoleRemoved;
    }
    return raw;
  }

  void _activateSuspendedBanner(BuildContext context, ApiError err) {
    for (final c in _otpCtrls) {
      c.clear();
    }
    _countdownTimer?.cancel();
    setState(() {
      _loading = false;
      _otpStep = false;
      _suspended = true;
      _suspendedReason = _resolveSuspensionReason(context, err);
      _errorText = null;
    });
  }

  Future<void> _sendOtp() async {
    final l10n = AppLocalizations.of(context);
    final mobile = _mobileCtrl.text.trim();
    if (!_mobileRegex.hasMatch(mobile)) {
      setState(() => _errorText = l10n.mobileInvalid);
      return;
    }

    setState(() {
      _loading = true;
      _errorText = null;
    });

    try {
      final devOtp = await AuthScope.of(context).requestOtp(mobile);
      if (!mounted) return;
      setState(() {
        _otpStep = true;
        _devOtpHint = devOtp;
        _loading = false;
      });
      _startResendCountdown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _otpFocus[0].requestFocus();
      });
    } on ApiError catch (err) {
      if (!mounted) return;
      if (err.code == 'ACCOUNT_SUSPENDED') {
        _activateSuspendedBanner(context, err);
        return;
      }
      final isMarathi = AppSettingsScope.of(context).isMarathi;
      setState(() {
        _loading = false;
        _errorText = err.localizedMessage(isMarathi: isMarathi);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = l10n.errorGeneric;
      });
    }
  }

  Future<void> _verifyOtp() async {
    final l10n = AppLocalizations.of(context);
    final otp = _enteredOtp;
    if (otp.length != 6) {
      setState(() => _errorText = l10n.otpLabel);
      return;
    }

    setState(() {
      _loading = true;
      _errorText = null;
    });

    try {
      final auth = AuthScope.of(context);
      final user = await auth.verifyOtp(_mobileCtrl.text.trim(), otp);
      if (!mounted) return;
      setState(() => _loading = false);
      if (auth.pendingRegistration || user.needsOnboarding) {
        context.go('/onboarding');
      } else if (user.isAdmin) {
        context.go('/admin/dashboard');
      } else {
        context.go('/farmer/dashboard');
      }
    } on ApiError catch (err) {
      if (!mounted) return;
      if (err.code == 'ACCOUNT_SUSPENDED') {
        _activateSuspendedBanner(context, err);
        return;
      }
      final isMarathi = AppSettingsScope.of(context).isMarathi;
      setState(() {
        _loading = false;
        _errorText = err.localizedMessage(isMarathi: isMarathi);
      });
      FcToast.show(context, _errorText!, isError: true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorText = l10n.errorGeneric;
      });
    }
  }

  void _onOtpDigitChanged(int index, String value) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 1) {
      // Support paste of full 6-digit OTP across boxes cleanly.
      for (int i = 0; i < 6; i++) {
        _otpCtrls[i].text = i < digitsOnly.length ? digitsOnly[i] : '';
      }
      final target = digitsOnly.length >= 6 ? 5 : digitsOnly.length;
      _otpFocus[target].requestFocus();
      if (digitsOnly.length == 6) {
        _verifyOtp();
      }
      return;
    }

    if (digitsOnly.isNotEmpty) {
      _otpCtrls[index].text = digitsOnly;
      _otpCtrls[index].selection = const TextSelection.collapsed(offset: 1);
      if (index < 5) {
        _otpFocus[index + 1].requestFocus();
      } else if (_enteredOtp.length == 6) {
        _verifyOtp();
      }
    } else if (index > 0) {
      _otpFocus[index - 1].requestFocus();
    }
    setState(() => _errorText = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppSettingsScope.of(context);
    final auth = AuthScope.of(context);
    final isMarathi = settings.isMarathi;
    final bannerErrorText = auth.sessionExpiredNotice && _errorText == null
        ? l10n.sessionExpiredNotice
        : _errorText;

    return Scaffold(
      backgroundColor: context.fcBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
                        child: Image.asset(
                          'assets/icons/farmer-favicon.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.agriculture_rounded,
                            size: 32,
                          ),
                        ),
                      ),
                      AppSpacing.gapSm,
                      Expanded(
                        child: Text(
                          l10n.appTitle,
                          style: AppTextStyles.title(context),
                        ),
                      ),
                      FcGhostButton(
                        label: settings.isMarathi
                            ? l10n.langShortEn
                            : l10n.langShortMr,
                        onPressed: () => settings.setLocale(
                          settings.isMarathi ? 'en' : 'mr',
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapXl,
                  Text(l10n.loginTitle, style: AppTextStyles.display(context)),
                  AppSpacing.gapXs,
                  Text(
                    _otpStep
                        ? l10n.otpSentTo(
                            formatLocaleDigits(
                              _mobileCtrl.text.trim(),
                              isMarathi: isMarathi,
                            ),
                          )
                        : l10n.loginSubtitle,
                    style: AppTextStyles.body(context, color: context.fcMuted),
                  ),
                  AppSpacing.gapLg,
                  FcCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_suspended) ...[
                          Semantics(
                            container: true,
                            liveRegion: true,
                            child: FcCard(
                              backgroundColor: AppColorTokens.tintAmberBg,
                              borderColor: AppColorTokens.amberText,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.accountSuspendedTitle,
                                    style: AppTextStyles.title(context),
                                  ),
                                  AppSpacing.gapXs,
                                  Text(
                                    const ApiError(
                                      code: 'ACCOUNT_SUSPENDED',
                                      message: '',
                                    ).localizedMessage(
                                      isMarathi: settings.isMarathi,
                                    ),
                                    style: AppTextStyles.body(context),
                                  ),
                                  if (_suspendedReason != null &&
                                      _suspendedReason!.isNotEmpty) ...[
                                    AppSpacing.gapXs,
                                    Text(
                                      _suspendedReason!,
                                      style: AppTextStyles.caption(
                                        context,
                                        color: context.fcInk,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  AppSpacing.gapMd,
                                  const CallAssistanceButton(),
                                ],
                              ),
                            ),
                          ),
                          AppSpacing.gapSm,
                          Align(
                            alignment: Alignment.center,
                            child: FcGhostButton(
                              label: l10n.supportTitle,
                              onPressed: () => context.push('/contact'),
                            ),
                          ),
                          AppSpacing.gapBase,
                        ],
                        if (!_otpStep) ...[
                          FcTextField(
                            key: const Key('login_mobile_field'),
                            label: l10n.mobileLabel,
                            controller: _mobileCtrl,
                            hint: l10n.mobileHint,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            prefixIcon: const Icon(Icons.phone_android_rounded),
                            errorText: bannerErrorText,
                            onChanged: (_) {
                              if (_errorText != null ||
                                  _suspended ||
                                  auth.sessionExpiredNotice) {
                                auth.clearSessionExpiredNotice();
                                setState(() {
                                  _errorText = null;
                                  _suspended = false;
                                  _suspendedReason = null;
                                });
                              }
                            },
                          ),
                          AppSpacing.gapBase,
                          FcPrimaryButton(
                            key: const Key('send_otp_button'),
                            label: l10n.sendOtp,
                            loading: _loading,
                            icon: Icons.sms_outlined,
                            onPressed: _suspended ? null : _sendOtp,
                          ),
                        ] else ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.otpLabel,
                                  style: AppTextStyles.caption(
                                    context,
                                    color: context.fcInk,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (_devOtpHint != null &&
                                  _devOtpHint!.isNotEmpty)
                                FcBadge(
                                  label: l10n.devOtpBadge(
                                    formatLocaleDigits(
                                      _devOtpHint!,
                                      isMarathi: settings.isMarathi,
                                    ),
                                  ),
                                  tone: FcBadgeTone.mint,
                                ),
                            ],
                          ),
                          AppSpacing.gapMd,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (i) {
                              return Flexible(
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(right: i == 5 ? 0 : 6),
                                  child: Focus(
                                    onKeyEvent: (_, event) {
                                      if (event is KeyDownEvent &&
                                          event.logicalKey ==
                                              LogicalKeyboardKey.backspace &&
                                          _otpCtrls[i].text.isEmpty &&
                                          i > 0) {
                                        _otpCtrls[i - 1].clear();
                                        _otpFocus[i - 1].requestFocus();
                                        return KeyEventResult.handled;
                                      }
                                      return KeyEventResult.ignored;
                                    },
                                    child: TextField(
                                      key: Key('otp_box_$i'),
                                      controller: _otpCtrls[i],
                                      focusNode: _otpFocus[i],
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      style: AppTextStyles.title(context),
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: AppSpacing.md,
                                          horizontal: 2,
                                        ),
                                      ),
                                      onChanged: (v) =>
                                          _onOtpDigitChanged(i, v),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          if (_errorText != null) ...[
                            AppSpacing.gapSm,
                            Text(
                              _errorText!,
                              style: AppTextStyles.caption(
                                context,
                                color: context.fcRed,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                          AppSpacing.gapBase,
                          FcPrimaryButton(
                            key: const Key('verify_otp_button'),
                            label: l10n.verifyOtp,
                            loading: _loading,
                            icon: Icons.verified_user_outlined,
                            onPressed: _verifyOtp,
                          ),
                          AppSpacing.gapSm,
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FcGhostButton(
                                label: _resendSeconds > 0
                                    ? l10n.resendOtpIn(
                                        formatLocaleDigits(
                                          _resendSeconds,
                                          isMarathi: isMarathi,
                                        ),
                                      )
                                    : l10n.resendOtp,
                                onPressed: _resendSeconds > 0 || _loading
                                    ? null
                                    : _sendOtp,
                              ),
                              FcGhostButton(
                                label: l10n.changeNumber,
                                color: context.fcMuted,
                                onPressed: () {
                                  _countdownTimer?.cancel();
                                  for (final c in _otpCtrls) {
                                    c.clear();
                                  }
                                  setState(() {
                                    _otpStep = false;
                                    _errorText = null;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSpacing.gapBase,
                  Center(
                    child: FcGhostButton(
                      key: const Key('login_contact_button'),
                      label: l10n.contactUsLink,
                      onPressed: () => context.push('/contact'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
