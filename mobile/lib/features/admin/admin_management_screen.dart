import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_bottom_sheet.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_input.dart';
import '../../shared/widgets/fc_skeleton.dart';
import '../../shared/widgets/fc_toast.dart';

enum AdminSection { reports, users, markets, content, settings }

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key, required this.section});

  final AdminSection section;

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  ApiError? _error;
  String _statusFilter = 'ALL';
  int _page = 1;
  int _total = 0;

  List<Map<String, dynamic>> _items = const [];
  List<Map<String, dynamic>> _polls = const [];

  bool _maintenanceMode = false;
  final _otpExpiryCtrl = TextEditingController(text: '5');
  final _supportHoursCtrl = TextEditingController(text: '8am-8pm');
  final _maxUploadCtrl = TextEditingController(text: '5');

  @override
  void initState() {
    super.initState();
    _load(1);
  }

  @override
  void didUpdateWidget(covariant AdminManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section) {
      _statusFilter = 'ALL';
      _searchCtrl.clear();
      _load(1);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _otpExpiryCtrl.dispose();
    _supportHoursCtrl.dispose();
    _maxUploadCtrl.dispose();
    super.dispose();
  }

  Future<void> _load(int page) async {
    setState(() {
      _loading = true;
      _error = null;
      _page = page;
    });
    try {
      final dio = DioClient.instance.dio;
      switch (widget.section) {
        case AdminSection.reports:
          final res = await DioClient.instance.guard(
            () => dio.get<Map<String, dynamic>>(
              '/api/admin/reports',
              queryParameters: {
                'page': page,
                'page_size': 15,
                if (_statusFilter != 'ALL') 'status': _statusFilter,
              },
            ),
          );
          if (!mounted) return;
          _setPaginated(res.data);
        case AdminSection.users:
          final res = await DioClient.instance.guard(
            () => dio.get<Map<String, dynamic>>(
              '/api/admin/users',
              queryParameters: {
                'page': page,
                'page_size': 15,
                if (_searchCtrl.text.trim().isNotEmpty)
                  'q': _searchCtrl.text.trim(),
                if (_statusFilter != 'ALL') 'status': _statusFilter,
              },
            ),
          );
          if (!mounted) return;
          _setPaginated(res.data);
        case AdminSection.markets:
          final res = await DioClient.instance.guard(
            () => dio.get<Map<String, dynamic>>(
              '/api/market-prices',
              queryParameters: {'page': page, 'page_size': 15},
            ),
          );
          if (!mounted) return;
          _setPaginated(res.data);
        case AdminSection.content:
          final contentRes = await DioClient.instance.guard(
            () => dio.get<Map<String, dynamic>>(
              '/api/admin/content',
              queryParameters: {'page': page, 'page_size': 15},
            ),
          );
          final pollsRes = await DioClient.instance.guard(
            () => dio.get<Map<String, dynamic>>(
              '/api/polls',
              queryParameters: {'page': 1, 'page_size': 20},
            ),
          );
          if (!mounted) return;
          _setPaginated(contentRes.data);
          final pollItems = (pollsRes.data?['items'] as List<dynamic>?) ?? [];
          setState(() {
            _polls = pollItems.whereType<Map<String, dynamic>>().toList();
          });
        case AdminSection.settings:
          final res = await DioClient.instance.guard(
            () => dio.get<Map<String, dynamic>>('/api/admin/settings'),
          );
          if (!mounted) return;
          final data = res.data ?? <String, dynamic>{};
          setState(() {
            _maintenanceMode = data['maintenanceMode'] == true;
            _otpExpiryCtrl.text =
                '${(data['otpExpiryMinutes'] as num?)?.toInt() ?? 5}';
            _supportHoursCtrl.text =
                (data['supportHours'] ?? '8am-8pm').toString();
            _maxUploadCtrl.text =
                '${(data['maxUploadMb'] as num?)?.toInt() ?? 5}';
            _loading = false;
          });
      }
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = const ApiError(
          code: 'ADMIN_LOAD_ERROR',
          message: 'Failed to load admin records',
        );
      });
    }
  }

  void _setPaginated(Map<String, dynamic>? data) {
    final raw = (data?['items'] as List<dynamic>?) ?? const [];
    setState(() {
      _items = raw.whereType<Map<String, dynamic>>().toList();
      _total = (data?['total'] as num?)?.toInt() ?? _items.length;
      _loading = false;
    });
  }

  Future<void> _mutate(
    Future<void> Function() run, {
    bool reload = true,
  }) async {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    try {
      await DioClient.instance.guard(run);
      if (!mounted) return;
      FcToast.show(context, l10n.adminActionSuccess);
      if (reload) await _load(_page);
    } on ApiError catch (err) {
      if (!mounted) return;
      FcToast.show(
        context,
        err.localizedMessage(isMarathi: isMarathi),
        isError: true,
      );
    }
  }

  Future<void> _rejectReportDialog(String reportId) async {
    final l10n = AppLocalizations.of(context);
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminRejectReasonTitle),
        content: FcTextField(
          label: l10n.reasonLabel,
          controller: reasonCtrl,
          hint: l10n.adminRejectReasonHint,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.adminRejectAction),
          ),
        ],
      ),
    );
    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();
    if (confirmed != true || reason.isEmpty || !mounted) return;
    await _mutate(
      () => DioClient.instance.dio.post<dynamic>(
        '/api/admin/reports/$reportId/reject',
        data: {'reason': reason},
      ),
    );
  }

  Future<void> _marketSheet([Map<String, dynamic>? existing]) async {
    final l10n = AppLocalizations.of(context);
    final cropCtrl =
        TextEditingController(text: (existing?['crop'] ?? 'सोयाबीन').toString());
    final cropEnCtrl = TextEditingController(
      text: (existing?['crop_en'] ?? 'Soybean').toString(),
    );
    final distCtrl = TextEditingController(
      text: (existing?['district'] ?? 'Ahmednagar').toString(),
    );
    final talukaCtrl = TextEditingController(
      text: (existing?['taluka'] ?? 'Rahuri').toString(),
    );
    final mktCtrl = TextEditingController(
      text: (existing?['market_name'] ?? 'राहुरी APMC').toString(),
    );
    final minCtrl =
        TextEditingController(text: '${existing?['min_price'] ?? 4500}');
    final avgCtrl =
        TextEditingController(text: '${existing?['avg_price'] ?? 4860}');
    final maxCtrl =
        TextEditingController(text: '${existing?['max_price'] ?? 5000}');

    await showFcBottomSheet<void>(
      context: context,
      title: existing == null
          ? l10n.adminAddMarketPrice
          : l10n.adminEditMarketPrice,
      builder: (ctx) => Column(
        children: [
          FcTextField(label: l10n.adminCropMrLabel, controller: cropCtrl),
          AppSpacing.gapSm,
          FcTextField(label: l10n.adminCropEnLabel, controller: cropEnCtrl),
          AppSpacing.gapSm,
          FcTextField(label: l10n.district, controller: distCtrl),
          AppSpacing.gapSm,
          FcTextField(label: l10n.taluka, controller: talukaCtrl),
          AppSpacing.gapSm,
          FcTextField(label: l10n.adminMarketNameLabel, controller: mktCtrl),
          AppSpacing.gapSm,
          FcTextField(
            label: l10n.adminMinPriceLabel,
            controller: minCtrl,
            keyboardType: TextInputType.number,
          ),
          AppSpacing.gapSm,
          FcTextField(
            label: l10n.adminAvgPriceLabel,
            controller: avgCtrl,
            keyboardType: TextInputType.number,
          ),
          AppSpacing.gapSm,
          FcTextField(
            label: l10n.adminMaxPriceLabel,
            controller: maxCtrl,
            keyboardType: TextInputType.number,
          ),
          AppSpacing.gapBase,
          FcPrimaryButton(
            label: l10n.saveChanges,
            onPressed: () async {
              final minP = int.tryParse(minCtrl.text.trim()) ?? 0;
              final avgP = int.tryParse(avgCtrl.text.trim()) ?? 0;
              final maxP = int.tryParse(maxCtrl.text.trim()) ?? 0;
              if (!(minP > 0 && avgP >= minP && maxP >= avgP)) {
                FcToast.show(ctx, l10n.adminPriceOrderError, isError: true);
                return;
              }
              Navigator.of(ctx).pop();
              final payload = {
                'crop': cropCtrl.text.trim(),
                'cropEn': cropEnCtrl.text.trim(),
                'district': distCtrl.text.trim(),
                'taluka': talukaCtrl.text.trim(),
                'marketName': mktCtrl.text.trim(),
                'minPrice': minP,
                'avgPrice': avgP,
                'maxPrice': maxP,
              };
              await _mutate(
                () => existing == null
                    ? DioClient.instance.dio
                        .post<dynamic>('/api/admin/market-prices', data: payload)
                    : DioClient.instance.dio.put<dynamic>(
                        '/api/admin/market-prices/${existing['id']}',
                        data: payload,
                      ),
              );
            },
          ),
        ],
      ),
    );

    cropCtrl.dispose();
    cropEnCtrl.dispose();
    distCtrl.dispose();
    talukaCtrl.dispose();
    mktCtrl.dispose();
    minCtrl.dispose();
    avgCtrl.dispose();
    maxCtrl.dispose();
  }

  Future<void> _contentSheet([Map<String, dynamic>? existing]) async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl =
        TextEditingController(text: (existing?['title'] ?? '').toString());
    final catCtrl = TextEditingController(
      text: (existing?['category'] ?? 'योजना').toString(),
    );
    final locCtrl = TextEditingController(
      text: (existing?['location'] ?? 'Ahmednagar').toString(),
    );
    final summaryCtrl =
        TextEditingController(text: (existing?['summary'] ?? '').toString());
    var urgent = existing?['urgent'] == true;
    var published = existing?['published'] ?? true;

    await showFcBottomSheet<void>(
      context: context,
      title: existing == null
          ? l10n.adminAddAnnouncement
          : l10n.adminEditAnnouncement,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Column(
          children: [
            FcTextField(label: l10n.adminTitleLabel, controller: titleCtrl),
            AppSpacing.gapSm,
            FcTextField(label: l10n.adminCategoryLabel, controller: catCtrl),
            AppSpacing.gapSm,
            FcTextField(label: l10n.adminLocationLabel, controller: locCtrl),
            AppSpacing.gapSm,
            FcTextField(
              label: l10n.adminSummaryLabel,
              controller: summaryCtrl,
              maxLines: 3,
            ),
            SwitchListTile(
              title: Text(l10n.adminUrgentToggle),
              value: urgent,
              onChanged: (v) => setSheetState(() => urgent = v),
            ),
            SwitchListTile(
              title: Text(l10n.adminPublishToggle),
              value: published == true,
              onChanged: (v) => setSheetState(() => published = v),
            ),
            AppSpacing.gapSm,
            FcPrimaryButton(
              label: l10n.saveChanges,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final payload = {
                  'title': titleCtrl.text.trim(),
                  'category': catCtrl.text.trim(),
                  'tone': 'green',
                  'summary': summaryCtrl.text.trim(),
                  'location': locCtrl.text.trim(),
                  'urgent': urgent,
                  'published': published == true,
                };
                await _mutate(
                  () => existing == null
                      ? DioClient.instance.dio
                          .post<dynamic>('/api/admin/content', data: payload)
                      : DioClient.instance.dio.put<dynamic>(
                          '/api/admin/content/${existing['id']}',
                          data: payload,
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );

    titleCtrl.dispose();
    catCtrl.dispose();
    locCtrl.dispose();
    summaryCtrl.dispose();
  }

  Future<void> _createPollSheet() async {
    final l10n = AppLocalizations.of(context);
    final qCtrl = TextEditingController();
    final dCtrl = TextEditingController(text: 'Ahmednagar');
    final optCtrl = TextEditingController();

    await showFcBottomSheet<void>(
      context: context,
      title: l10n.adminNewPoll,
      builder: (ctx) => Column(
        children: [
          FcTextField(label: l10n.adminPollQuestion, controller: qCtrl),
          AppSpacing.gapSm,
          FcTextField(label: l10n.district, controller: dCtrl),
          AppSpacing.gapSm,
          FcTextField(
            label: l10n.adminPollOptionsHint,
            controller: optCtrl,
            maxLines: 4,
          ),
          AppSpacing.gapBase,
          FcPrimaryButton(
            label: l10n.createAction,
            onPressed: () async {
              final opts = optCtrl.text
                  .split('\n')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              if (qCtrl.text.trim().isEmpty || opts.length < 2) {
                FcToast.show(ctx, l10n.adminPollOptionsHint, isError: true);
                return;
              }
              Navigator.of(ctx).pop();
              await _mutate(
                () => DioClient.instance.dio.post<dynamic>(
                  '/api/admin/polls',
                  data: {
                    'question': qCtrl.text.trim(),
                    'district': dCtrl.text.trim(),
                    'options': opts,
                  },
                ),
              );
            },
          ),
        ],
      ),
    );

    qCtrl.dispose();
    dCtrl.dispose();
    optCtrl.dispose();
  }

  String _sectionTitle(AppLocalizations l10n) => switch (widget.section) {
        AdminSection.reports => l10n.adminNavReports,
        AdminSection.users => l10n.adminNavUsers,
        AdminSection.markets => l10n.adminNavMarkets,
        AdminSection.content => l10n.adminNavContent,
        AdminSection.settings => l10n.adminNavSettings,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return RefreshIndicator(
      color: context.fcPrimary,
      onRefresh: () => _load(_page),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(_sectionTitle(l10n), style: AppTextStyles.heading(context)),
              if (widget.section == AdminSection.markets)
                FcPrimaryButton(
                  expand: false,
                  label: l10n.adminAddMarketPrice,
                  icon: Icons.add_rounded,
                  onPressed: _marketSheet,
                ),
              if (widget.section == AdminSection.content)
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminNewPoll,
                      onPressed: _createPollSheet,
                    ),
                    FcPrimaryButton(
                      expand: false,
                      label: l10n.adminAddAnnouncement,
                      onPressed: _contentSheet,
                    ),
                  ],
                ),
            ],
          ),
          if (widget.section == AdminSection.users) ...[
            AppSpacing.gapMd,
            FcTextField(
              label: l10n.adminNavUsers,
              controller: _searchCtrl,
              hint: l10n.adminSearchUsers,
              prefixIcon: const Icon(Icons.search_rounded),
              onChanged: (_) => _load(1),
            ),
          ],
          if (widget.section == AdminSection.users ||
              widget.section == AdminSection.reports) ...[
            AppSpacing.gapSm,
            FcDropdownField<String>(
              label: l10n.statusLabel,
              value: _statusFilter,
              items: [
                DropdownMenuItem(value: 'ALL', child: Text(l10n.adminAllStatus)),
                if (widget.section == AdminSection.users) ...[
                  DropdownMenuItem(
                    value: 'ACTIVE',
                    child: Text(l10n.adminStatusActive),
                  ),
                  DropdownMenuItem(
                    value: 'SUSPENDED',
                    child: Text(l10n.adminStatusSuspended),
                  ),
                ] else ...[
                  DropdownMenuItem(
                    value: 'SUBMITTED',
                    child: Text(l10n.adminStatusSubmitted),
                  ),
                  DropdownMenuItem(
                    value: 'APPROVED',
                    child: Text(l10n.adminStatusApproved),
                  ),
                  DropdownMenuItem(
                    value: 'REJECTED',
                    child: Text(l10n.adminStatusRejected),
                  ),
                ],
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() => _statusFilter = v);
                _load(1);
              },
            ),
          ],
          AppSpacing.gapBase,
          FcLoadSwitcher(
            loading: _loading,
            skeleton: const FcListSkeleton(itemCount: 4),
            child: _error != null
                ? FcErrorState(
                    message: _error!.localizedMessage(isMarathi: isMarathi),
                    isOffline: _error!.isOffline,
                    onRetry: () => _load(_page),
                  )
                : widget.section == AdminSection.settings
                    ? _buildSettings(context, l10n)
                    : _buildItems(context, l10n, isMarathi),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings(BuildContext context, AppLocalizations l10n) {
    return FcCard(
      child: Column(
        children: [
          SwitchListTile(
            title: Text(l10n.adminMaintenanceMode),
            value: _maintenanceMode,
            onChanged: (v) => setState(() => _maintenanceMode = v),
          ),
          AppSpacing.gapMd,
          FcTextField(
            label: l10n.adminOtpExpiry,
            controller: _otpExpiryCtrl,
            keyboardType: TextInputType.number,
          ),
          AppSpacing.gapMd,
          FcTextField(
            label: l10n.adminSupportHours,
            controller: _supportHoursCtrl,
          ),
          AppSpacing.gapMd,
          FcTextField(
            label: l10n.adminMaxUpload,
            controller: _maxUploadCtrl,
            keyboardType: TextInputType.number,
          ),
          AppSpacing.gapLg,
          FcPrimaryButton(
            label: l10n.adminSaveSettings,
            onPressed: () => _mutate(
              () => DioClient.instance.dio.put<dynamic>(
                '/api/admin/settings',
                data: {
                  'maintenanceMode': _maintenanceMode,
                  'otpExpiryMinutes': int.tryParse(_otpExpiryCtrl.text) ?? 5,
                  'supportHours': _supportHoursCtrl.text.trim(),
                  'maxUploadMb': int.tryParse(_maxUploadCtrl.text) ?? 5,
                },
              ),
              reload: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItems(
    BuildContext context,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    if (_items.isEmpty && _polls.isEmpty) {
      return const FcEmptyState();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _buildRowCard(context, row, l10n, isMarathi),
          ),
        if (_page * 15 < _total)
          FcSecondaryButton(
            label: l10n.loadMore,
            onPressed: () => _load(_page + 1),
          ),
        if (widget.section == AdminSection.content && _polls.isNotEmpty) ...[
          AppSpacing.gapLg,
          Text(l10n.adminPollsHeading, style: AppTextStyles.title(context)),
          AppSpacing.gapSm,
          for (final poll in _polls)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _buildPollCard(context, poll, l10n, isMarathi),
            ),
        ],
      ],
    );
  }

  Widget _buildRowCard(
    BuildContext context,
    Map<String, dynamic> row,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    final id = (row['id'] ?? '').toString();
    return switch (widget.section) {
      AdminSection.reports => () {
          final status = (row['status'] ?? 'SUBMITTED').toString();
          final avg = (row['average_price'] as num?)?.toInt();
          return FcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        (row['title'] ?? '').toString(),
                        style: AppTextStyles.title(context),
                      ),
                    ),
                    FcBadge(
                      label: status == 'APPROVED'
                          ? l10n.adminStatusApproved
                          : status == 'REJECTED'
                              ? l10n.adminStatusRejected
                              : l10n.adminStatusSubmitted,
                      tone: status == 'APPROVED'
                          ? FcBadgeTone.mint
                          : status == 'REJECTED'
                              ? FcBadgeTone.red
                              : FcBadgeTone.amber,
                    ),
                  ],
                ),
                AppSpacing.gapXs,
                Text(
                  [
                    FarmerCatalog.districtLabel(
                      (row['location'] ?? '').toString(),
                      isMarathi: isMarathi,
                    ),
                    if (avg != null) formatRupees(avg, isMarathi: isMarathi),
                  ].where((s) => s.isNotEmpty).join(' • '),
                  style: AppTextStyles.caption(context, color: context.fcMuted),
                ),
                AppSpacing.gapSm,
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminApproveAction,
                      onPressed: () => _mutate(
                        () => DioClient.instance.dio
                            .post<dynamic>('/api/admin/reports/$id/approve'),
                      ),
                    ),
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminRejectAction,
                      onPressed: () => _rejectReportDialog(id),
                    ),
                  ],
                ),
              ],
            ),
          );
        }(),
      AdminSection.users => () {
          final active = (row['status'] ?? 'ACTIVE').toString() == 'ACTIVE';
          final place = [
            FarmerCatalog.talukaLabel(
              (row['taluka'] ?? '').toString(),
              isMarathi: isMarathi,
            ),
            FarmerCatalog.districtLabel(
              (row['district'] ?? '').toString(),
              isMarathi: isMarathi,
            ),
          ].where((s) => s.isNotEmpty).join(', ');
          return FcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        (row['name'] ?? '').toString(),
                        style: AppTextStyles.title(context),
                      ),
                    ),
                    FcBadge(
                      label: active
                          ? l10n.adminStatusActive
                          : l10n.adminStatusSuspended,
                      tone: active ? FcBadgeTone.mint : FcBadgeTone.red,
                    ),
                  ],
                ),
                AppSpacing.gapXs,
                Text(
                  [
                    formatLocaleDigits(
                      (row['mobile'] ?? '').toString(),
                      isMarathi: isMarathi,
                    ),
                    if (place.isNotEmpty) place,
                  ].join(' • '),
                  style: AppTextStyles.caption(context, color: context.fcMuted),
                ),
                AppSpacing.gapSm,
                FcSecondaryButton(
                  expand: false,
                  label: active
                      ? l10n.adminSuspendAction
                      : l10n.adminActivateAction,
                  onPressed: () => _mutate(
                    () => DioClient.instance.dio.patch<dynamic>(
                      '/api/admin/users/$id/status',
                      data: {
                        'status': active ? 'SUSPENDED' : 'ACTIVE',
                        if (active) 'reason': l10n.adminSuspendAction,
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        }(),
      AdminSection.markets => () {
          final crop = isMarathi
              ? (row['name_mr'] ?? row['crop'] ?? '').toString()
              : (row['name_en'] ?? row['crop_en'] ?? row['crop'] ?? '')
                  .toString();
          final avg = (row['avg_price'] as num?)?.toInt() ?? 0;
          return FcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(crop, style: AppTextStyles.title(context)),
                    ),
                    Text(
                      formatRupees(avg, isMarathi: isMarathi),
                      style: AppTextStyles.title(
                        context,
                        color: context.fcPrimaryDeep,
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapXs,
                Text(
                  FarmerCatalog.districtLabel(
                    (row['district'] ?? '').toString(),
                    isMarathi: isMarathi,
                  ),
                  style: AppTextStyles.caption(context, color: context.fcMuted),
                ),
                AppSpacing.gapSm,
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminEditAction,
                      onPressed: () => _marketSheet(row),
                    ),
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminDeleteAction,
                      onPressed: () => _mutate(
                        () => DioClient.instance.dio
                            .delete<dynamic>('/api/admin/market-prices/$id'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }(),
      AdminSection.content => () {
          final published = row['published'] == true;
          return FcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (row['title'] ?? '').toString(),
                  style: AppTextStyles.title(context),
                ),
                AppSpacing.gapXs,
                Text(
                  FarmerCatalog.updateCategoryLabel(
                    (row['category'] ?? '').toString(),
                    isMarathi: isMarathi,
                  ),
                  style: AppTextStyles.caption(context, color: context.fcMuted),
                ),
                AppSpacing.gapSm,
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminEditAction,
                      onPressed: () => _contentSheet(row),
                    ),
                    FcSecondaryButton(
                      expand: false,
                      label: published
                          ? l10n.adminUnpublishAction
                          : l10n.adminPublishAction,
                      onPressed: () => _mutate(
                        () => DioClient.instance.dio.post<dynamic>(
                          '/api/admin/content/$id/publish',
                          data: {'published': !published},
                        ),
                      ),
                    ),
                    FcSecondaryButton(
                      expand: false,
                      label: l10n.adminDeleteAction,
                      onPressed: () => _mutate(
                        () => DioClient.instance.dio
                            .delete<dynamic>('/api/admin/content/$id'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }(),
      AdminSection.settings => const SizedBox.shrink(),
    };
  }

  Widget _buildPollCard(
    BuildContext context,
    Map<String, dynamic> poll,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    final id = (poll['id'] ?? '').toString();
    final closed = poll['closed'] == true;
    final votes = (poll['totalVotes'] as num?)?.toInt() ?? 0;
    return FcCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (poll['question'] ?? '').toString(),
                  style: AppTextStyles.title(context),
                ),
              ),
              FcBadge(
                label: closed ? l10n.pollClosed : l10n.adminStatusActive,
                tone: closed ? FcBadgeTone.neutral : FcBadgeTone.mint,
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            l10n.totalVotes(formatIndianNumber(votes, isMarathi: isMarathi)),
            style: AppTextStyles.caption(context, color: context.fcMuted),
          ),
          AppSpacing.gapSm,
          FcSecondaryButton(
            expand: false,
            label: closed ? l10n.adminReopenPoll : l10n.adminClosePoll,
            onPressed: () => _mutate(
              () => DioClient.instance.dio.put<dynamic>(
                '/api/admin/polls/$id',
                data: {
                  'question': poll['question'],
                  'district': poll['district'],
                  'closed': !closed,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
