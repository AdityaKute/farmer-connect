import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import '../support/need_help_card.dart';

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
      setState(() {
        _totalFarmers = (data['totalFarmers'] as num?)?.toInt() ?? 0;
        _pendingReports = (data['pendingReports'] as num?)?.toInt() ?? 0;
        _approvalsToday = (data['approvalsToday'] as num?)?.toInt() ?? 0;
        _activeMarkets = (data['activeMarkets'] as num?)?.toInt() ?? 0;
        _totalPolls = (data['totalPolls'] as num?)?.toInt() ?? 0;
        _dbUp = (data['databaseStatus'] ?? 'up').toString() == 'up';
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.adminDashboardTitle,
                  style: AppTextStyles.heading(context),
                ),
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
                          final tileWidth =
                              (constraints.maxWidth - (cols - 1) * AppSpacing.sm) /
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
                      AppSpacing.gapBase,
                      FcCard(
                        onTap: () => context.go('/admin/reports'),
                        child: Row(
                          children: [
                            Icon(
                              Icons.manage_accounts_outlined,
                              color: context.fcPrimaryDeep,
                            ),
                            AppSpacing.gapMd,
                            Expanded(
                              child: Text(
                                l10n.adminOpenManagement,
                                style: AppTextStyles.title(context),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: context.fcPrimaryDeep,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapMd,
                      const NeedHelpCard(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
