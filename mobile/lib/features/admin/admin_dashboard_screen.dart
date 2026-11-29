import 'package:go_router/go_router.dart';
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
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import '../support/need_help_card.dart';

class _ActivityPoint {
  const _ActivityPoint({required this.label, required this.count});

  final String label;
  final int count;
}

class _RecentReportRow {
  const _RecentReportRow({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.status,
  });

  final String id;
  final String title;
  final String type;
  final String location;
  final String status;
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  ApiError? _error;
  int _totalFarmers = 0;
  int _pendingReports = 0;
  int _approvalsToday = 0;
  int _activeMarkets = 0;
  int _totalPolls = 0;
  bool _dbUp = true;
  List<_ActivityPoint> _activity = const [];
  List<_RecentReportRow> _recentQueue = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio
            .get<Map<String, dynamic>>('/api/admin/dashboard'),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final stats = (data['stats'] as Map<String, dynamic>?) ?? data;
      final health = (data['health'] as Map<String, dynamic>?) ?? const {};
      final dbStatus =
          (health['database'] ?? data['databaseStatus'] ?? 'up').toString();

      final activity = ((data['activityChart'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(
            (pt) => _ActivityPoint(
              label: (pt['label'] ?? '').toString(),
              count: (pt['count'] as num?)?.toInt() ?? 0,
            ),
          )
          .toList();

      final queue = ((data['recentActivity'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(
            (row) => _RecentReportRow(
              id: (row['id'] ?? '').toString(),
              title: (row['title'] ?? '').toString(),
              type: (row['report_type'] ?? '').toString(),
              location: (row['location'] ?? '').toString(),
              status: (row['status'] ?? 'SUBMITTED').toString(),
            ),
          )
          .toList();

      setState(() {
        _totalFarmers = (stats['totalFarmers'] as num?)?.toInt() ?? 0;
        _pendingReports = (stats['pendingReports'] as num?)?.toInt() ?? 0;
        _approvalsToday = (stats['approvalsToday'] as num?)?.toInt() ?? 0;
        _activeMarkets = (stats['activeMarkets'] as num?)?.toInt() ?? 0;
        _totalPolls = (stats['totalPolls'] as num?)?.toInt() ?? 0;
        _dbUp = dbStatus == 'up';
        _activity = activity;
        _recentQueue = queue;
        _loading = false;
      });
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
          code: 'ADMIN_DASHBOARD_ERROR',
          message: 'Unable to load admin metrics',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return RefreshIndicator(
      color: context.fcPrimary,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                l10n.adminDashboardTitle,
                style: AppTextStyles.heading(context),
              ),
              FcBadge(
                label: _dbUp ? l10n.adminDbUp : l10n.adminDbDown,
                tone: _dbUp ? FcBadgeTone.mint : FcBadgeTone.red,
              ),
            ],
          ),
          AppSpacing.gapBase,
          FcLoadSwitcher(
            loading: _loading,
            skeleton: const FcDashboardSkeleton(),
            child: _error != null
                ? FcErrorState(
                    message: _error!.localizedMessage(isMarathi: isMarathi),
                    isOffline: _error!.isOffline,
                    onRetry: _load,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 720 ? 3 : 2;
                          final tileWidth = (constraints.maxWidth -
                                  (cols - 1) * AppSpacing.sm) /
                              cols;
                          final items = [
                            (
                              label: l10n.adminTotalFarmers,
                              value: formatIndianNumber(
                                _totalFarmers,
                                isMarathi: isMarathi,
                              ),
                              icon: Icons.people_outline_rounded,
                            ),
                            (
                              label: l10n.adminPendingReports,
                              value: formatIndianNumber(
                                _pendingReports,
                                isMarathi: isMarathi,
                              ),
                              icon: Icons.assignment_late_outlined,
                            ),
                            (
                              label: l10n.adminApprovalsToday,
                              value: formatIndianNumber(
                                _approvalsToday,
                                isMarathi: isMarathi,
                              ),
                              icon: Icons.task_alt_rounded,
                            ),
                            (
                              label: l10n.adminActiveMarkets,
                              value: formatIndianNumber(
                                _activeMarkets,
                                isMarathi: isMarathi,
                              ),
                              icon: Icons.storefront_outlined,
                            ),
                            (
                              label: l10n.adminTotalPolls,
                              value: formatIndianNumber(
                                _totalPolls,
                                isMarathi: isMarathi,
                              ),
                              icon: Icons.how_to_vote_outlined,
                            ),
                          ];
                          return Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: items.map((m) {
                              return SizedBox(
                                width: tileWidth,
                                child: FcCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        m.icon,
                                        color: context.fcPrimaryDeep,
                                      ),
                                      AppSpacing.gapSm,
                                      Text(
                                        m.value,
                                        style: AppTextStyles.heading(context),
                                      ),
                                      AppSpacing.gapXs,
                                      Text(
                                        m.label,
                                        style: AppTextStyles.caption(
                                          context,
                                          color: context.fcMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      if (_activity.isNotEmpty) ...[
                        AppSpacing.gapBase,
                        FcCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.adminWeeklyActivity,
                                style: AppTextStyles.title(context),
                              ),
                              AppSpacing.gapMd,
                              for (final pt in _activity)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.xs,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          formatLocaleDigits(
                                            pt.label,
                                            isMarathi: isMarathi,
                                          ),
                                          style: AppTextStyles.caption(context),
                                        ),
                                      ),
                                      Text(
                                        formatIndianNumber(
                                          pt.count,
                                          isMarathi: isMarathi,
                                        ),
                                        style: AppTextStyles.title(
                                          context,
                                          color: context.fcPrimaryDeep,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (_recentQueue.isNotEmpty) ...[
                        AppSpacing.gapBase,
                        FcCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.adminRecentQueue,
                                      style: AppTextStyles.title(context),
                                    ),
                                  ),
                                  FcGhostButton(
                                    label: l10n.seeAll,
                                    onPressed: () =>
                                        context.go('/admin/reports'),
                                  ),
                                ],
                              ),
                              AppSpacing.gapSm,
                              for (final row in _recentQueue)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              row.title,
                                              style: AppTextStyles.body(
                                                context,
                                              ),
                                            ),
                                            if (row.location.isNotEmpty)
                                              Text(
                                                FarmerCatalog.districtLabel(
                                                  row.location,
                                                  isMarathi: isMarathi,
                                                ),
                                                style: AppTextStyles.caption(
                                                  context,
                                                  color: context.fcMuted,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      FcBadge(
                                        label: switch (row.status) {
                                          'APPROVED' =>
                                            l10n.adminStatusApproved,
                                          'REJECTED' =>
                                            l10n.adminStatusRejected,
                                          _ => l10n.adminStatusSubmitted,
                                        },
                                        tone: switch (row.status) {
                                          'APPROVED' => FcBadgeTone.mint,
                                          'REJECTED' => FcBadgeTone.red,
                                          _ => FcBadgeTone.amber,
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      AppSpacing.gapBase,
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FcSecondaryButton(
                            expand: false,
                            label: l10n.adminNavReports,
                            icon: Icons.assignment_late_outlined,
                            onPressed: () => context.go('/admin/reports'),
                          ),
                          FcSecondaryButton(
                            expand: false,
                            label: l10n.adminNavUsers,
                            icon: Icons.people_outline_rounded,
                            onPressed: () => context.go('/admin/users'),
                          ),
                          FcSecondaryButton(
                            expand: false,
                            label: l10n.adminNavMarkets,
                            icon: Icons.storefront_outlined,
                            onPressed: () => context.go('/admin/markets'),
                          ),
                          FcSecondaryButton(
                            expand: false,
                            label: l10n.adminNavContent,
                            icon: Icons.campaign_outlined,
                            onPressed: () => context.go('/admin/content'),
                          ),
                          FcSecondaryButton(
                            expand: false,
                            label: l10n.adminNavSettings,
                            icon: Icons.settings_outlined,
                            onPressed: () => context.go('/admin/settings'),
                          ),
                        ],
                      ),
                      AppSpacing.gapBase,
                      const NeedHelpCard(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
