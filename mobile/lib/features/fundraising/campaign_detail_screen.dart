import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_bottom_sheet.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_input.dart';
import '../../shared/widgets/fc_progress.dart';
import '../../shared/widgets/fc_skeleton.dart';
import '../../shared/widgets/fc_toast.dart';
import 'fundraising_screen.dart';

class CampaignDetailScreen extends StatefulWidget {
  const CampaignDetailScreen({
    super.key,
    required this.campaignId,
    this.campaign,
  });

  final String campaignId;
  final CampaignItem? campaign;

  @override
  State<CampaignDetailScreen> createState() => _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends State<CampaignDetailScreen> {
  final _amountCtrl = TextEditingController(text: '250');
  CampaignItem? _campaign;
  String _paymentMethod = 'UPI';
  bool _loading = true;
  bool _paymentConfigured = true;
  bool _reviewStep = false;
  bool _submitting = false;
  bool _contributedSuccess = false;
  int _extraRaised = 0;
  int _extraContributors = 0;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _campaign = widget.campaign;
    _loading = widget.campaign == null;
    _loadDetail();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    if (_campaign == null) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.get<Map<String, dynamic>>(
          '/api/campaigns/${widget.campaignId}',
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final rawCampaign = data['campaign'];
      setState(() {
        if (rawCampaign is Map<String, dynamic>) {
          _campaign = CampaignItem.fromJson(rawCampaign);
        }
        if (data.containsKey('paymentConfigured')) {
          _paymentConfigured = data['paymentConfigured'] == true;
        }
        _loading = false;
        _error = null;
      });
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_campaign == null) _error = err;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_campaign == null) {
          _error = const ApiError(
            code: 'CAMPAIGN_ERROR',
            message: 'Unable to load campaign',
          );
        }
      });
    }
  }

  void _enterReview() {
    final amount = int.tryParse(_amountCtrl.text.trim()) ?? 0;
    final l10n = AppLocalizations.of(context);
    if (amount < 50) {
      FcToast.show(context, l10n.minContributionAmount, isError: true);
      return;
    }
    setState(() => _reviewStep = true);
  }

  Future<void> _contribute() async {
    final amount = int.tryParse(_amountCtrl.text.trim()) ?? 0;
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    if (amount < 50) {
      FcToast.show(context, l10n.minContributionAmount, isError: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.post<Map<String, dynamic>>(
          '/api/campaigns/${widget.campaignId}/contributions',
          data: {'amount': amount, 'paymentMethod': _paymentMethod},
        ),
      );
      if (!mounted) return;
      final postData = res.data ?? <String, dynamic>{};
      Map<String, dynamic> receiptData = postData;

      final contributionId = (postData['contributionId'] ?? '').toString();
      if (contributionId.isNotEmpty) {
        try {
          final receiptRes = await DioClient.instance.guard(
            () => DioClient.instance.dio.get<Map<String, dynamic>>(
              '/api/contributions/$contributionId/receipt',
            ),
          );
          if (receiptRes.data != null) {
            receiptData = receiptRes.data!;
          }
        } catch (_) {
          // Keep POST payload receipt metadata if GET receipt fails.
        }
      }
      if (!mounted) return;

      final status = (receiptData['status'] ?? postData['status'] ?? 'PENDING')
          .toString();
      final receiptCode = (receiptData['receipt_code'] ??
              receiptData['receiptCode'] ??
              postData['receiptCode'] ??
              'FC-RECEIPT')
          .toString();
      final orderId =
          (receiptData['order_id'] ?? receiptData['orderId'] ?? '').toString();
      final paidAmount =
          (receiptData['amount'] as num?)?.toInt() ?? amount;
      final method = (receiptData['payment_method'] ??
              receiptData['paymentMethod'] ??
              _paymentMethod)
          .toString();

      setState(() {
        _submitting = false;
        _reviewStep = false;
        if (status == 'SUCCESS') {
          _contributedSuccess = true;
          _extraRaised += paidAmount;
          _extraContributors += 1;
        }
      });

      await showFcBottomSheet<void>(
        context: context,
        title: l10n.receiptTitle,
        builder: (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FcBadge(
              label: status == 'SUCCESS'
                  ? l10n.statusSuccess
                  : status == 'PENDING'
                      ? l10n.statusPending
                      : l10n.statusFailed,
              tone: status == 'SUCCESS'
                  ? FcBadgeTone.mint
                  : status == 'PENDING'
                      ? FcBadgeTone.amber
                      : FcBadgeTone.red,
            ),
            AppSpacing.gapMd,
            Text(
              '${formatRupees(paidAmount, isMarathi: isMarathi)} • ${method == 'CARD' ? l10n.paymentMethodCard : l10n.paymentMethodUpi}',
              style: AppTextStyles.display(context, color: context.fcPrimaryDeep),
            ),
            AppSpacing.gapXs,
            Text(
              l10n.receiptCode(receiptCode),
              style: AppTextStyles.body(context),
            ),
            if (orderId.isNotEmpty) ...[
              AppSpacing.gapXs,
              Text(
                orderId,
                style: AppTextStyles.caption(context, color: context.fcMuted),
              ),
            ],
            AppSpacing.gapBase,
            FcPrimaryButton(
              label: l10n.doneAction,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _reviewStep = false;
      });
      FcToast.show(
        context,
        err.localizedMessage(isMarathi: AppSettingsScope.of(context).isMarathi),
        isError: true,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _reviewStep = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final item = _campaign;
    final raised = (item?.raisedAmount ?? 0) + _extraRaised;
    final goal = item?.goalAmount ?? 10000;
    final contributors = (item?.contributorCount ?? 0) + _extraContributors;
    final reviewAmount = int.tryParse(_amountCtrl.text.trim()) ?? 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_contributedSuccess);
      },
      child: Scaffold(
        backgroundColor: context.fcBackground,
        appBar: AppBar(title: Text(item?.title ?? l10n.fundraisingTitle)),
        body: SafeArea(
          child: FcLoadSwitcher(
            loading: _loading,
            skeleton: const Padding(
              padding: AppSpacing.pagePadding,
              child: FcListSkeleton(itemCount: 2),
            ),
            child: _error != null && item == null
                ? Padding(
                    padding: AppSpacing.pagePadding,
                    child: FcErrorState(
                      message: _error!.localizedMessage(isMarathi: isMarathi),
                      isOffline: _error!.isOffline,
                      onRetry: _loadDetail,
                    ),
                  )
                : RefreshIndicator(
                    color: context.fcPrimary,
                    onRefresh: _loadDetail,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: AppSpacing.pagePadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item != null) ...[
                            FcCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    children: [
                                      if (item.verified)
                                        FcBadge(
                                          label: l10n.verifiedBadge,
                                          tone: FcBadgeTone.mint,
                                        ),
                                      FcBadge(
                                        label: FarmerCatalog.talukaLabel(
                                          item.location,
                                          isMarathi: isMarathi,
                                        ),
                                      ),
                                    ],
                                  ),
                                  AppSpacing.gapSm,
                                  Text(
                                    item.title,
                                    style: AppTextStyles.heading(context),
                                  ),
                                  AppSpacing.gapXs,
                                  Text(
                                    item.beneficiary,
                                    style: AppTextStyles.caption(
                                      context,
                                      color: context.fcMuted,
                                    ),
                                  ),
                                  AppSpacing.gapBase,
                                  FcLabeledProgress(
                                    value: raised,
                                    max: goal,
                                    leadingText: l10n.raisedOfGoal(
                                      formatIndianNumber(
                                        raised,
                                        isMarathi: isMarathi,
                                      ),
                                      formatIndianNumber(
                                        goal,
                                        isMarathi: isMarathi,
                                      ),
                                    ),
                                    trailingText: l10n.contributorsCount(
                                      formatIndianNumber(
                                        contributors,
                                        isMarathi: isMarathi,
                                      ),
                                    ),
                                  ),
                                  AppSpacing.gapBase,
                                  Text(
                                    item.story,
                                    style: AppTextStyles.body(context),
                                  ),
                                ],
                              ),
                            ),
                            AppSpacing.gapBase,
                          ],
                          if (!_paymentConfigured) ...[
                            FcCard(
                              backgroundColor: context.fcTintAmber,
                              borderColor: context.fcAmberText.withValues(
                                alpha: 0.3,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.payments_outlined,
                                    color: context.fcAmberText,
                                  ),
                                  AppSpacing.gapMd,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.paymentNotConfiguredTitle,
                                          style: AppTextStyles.title(context),
                                        ),
                                        AppSpacing.gapXs,
                                        Text(
                                          l10n.paymentNotConfiguredDesc,
                                          style: AppTextStyles.caption(
                                            context,
                                            color: context.fcMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppSpacing.gapBase,
                          ],
                          FcCard(
                            child: _reviewStep
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.reviewContribution,
                                        style: AppTextStyles.title(context),
                                      ),
                                      AppSpacing.gapMd,
                                      Text(
                                        '${formatRupees(reviewAmount, isMarathi: isMarathi)} • ${_paymentMethod == 'CARD' ? l10n.paymentMethodCard : l10n.paymentMethodUpi}',
                                        style: AppTextStyles.display(
                                          context,
                                          color: context.fcPrimaryDeep,
                                        ),
                                      ),
                                      if (item != null) ...[
                                        AppSpacing.gapXs,
                                        Text(
                                          item.title,
                                          style: AppTextStyles.body(
                                            context,
                                            color: context.fcMuted,
                                          ),
                                        ),
                                      ],
                                      AppSpacing.gapBase,
                                      FcPrimaryButton(
                                        label: l10n.confirmAndPay,
                                        loading: _submitting,
                                        icon: Icons.verified_user_outlined,
                                        onPressed:
                                            _paymentConfigured && !_submitting
                                                ? _contribute
                                                : null,
                                      ),
                                      AppSpacing.gapSm,
                                      FcSecondaryButton(
                                        label: l10n.editAmount,
                                        onPressed: _submitting
                                            ? null
                                            : () => setState(
                                                  () => _reviewStep = false,
                                                ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.contributeNow,
                                        style: AppTextStyles.title(context),
                                      ),
                                      AppSpacing.gapMd,
                                      Wrap(
                                        spacing: AppSpacing.sm,
                                        runSpacing: AppSpacing.sm,
                                        children: [100, 250, 500, 1000]
                                            .map((amt) {
                                          return ChoiceChip(
                                            label: Text(
                                              l10n.rupeesAmount(
                                                formatIndianNumber(
                                                  amt,
                                                  isMarathi: isMarathi,
                                                ),
                                              ),
                                            ),
                                            selected:
                                                _amountCtrl.text.trim() == '$amt',
                                            onSelected: _paymentConfigured
                                                ? (_) {
                                                    setState(
                                                      () =>
                                                          _amountCtrl.text = '$amt',
                                                    );
                                                  }
                                                : null,
                                          );
                                        }).toList(),
                                      ),
                                      AppSpacing.gapMd,
                                      FcTextField(
                                        label: l10n.amountRupees,
                                        controller: _amountCtrl,
                                        enabled: _paymentConfigured,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                        ],
                                      ),
                                      AppSpacing.gapMd,
                                      FcDropdownField<String>(
                                        label: l10n.paymentMethod,
                                        value: _paymentMethod,
                                        items: [
                                          DropdownMenuItem(
                                            value: 'UPI',
                                            child: Text(l10n.paymentMethodUpi),
                                          ),
                                          DropdownMenuItem(
                                            value: 'CARD',
                                            child: Text(l10n.paymentMethodCard),
                                          ),
                                        ],
                                        onChanged: _paymentConfigured
                                            ? (v) {
                                                if (v != null) {
                                                  setState(
                                                    () => _paymentMethod = v,
                                                  );
                                                }
                                              }
                                            : null,
                                      ),
                                      AppSpacing.gapBase,
                                      FcPrimaryButton(
                                        label: l10n.contributeNow,
                                        loading: _submitting,
                                        icon: Icons.favorite_outline_rounded,
                                        onPressed: _paymentConfigured
                                            ? _enterReview
                                            : null,
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
