import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/auth/auth_store.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/animations/count_up.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import '../market/market_models.dart';
import '../support/need_help_card.dart';
import '../updates/updates_models.dart';
import '../updates/updates_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  bool _firstLoad = true;
  ApiError? _error;

  String _farmerName = '';
  String _village = '';
  String _taluka = '';
  String _district = '';
  Map<String, dynamic> _weather = const {};
  List<MarketRateItem> _highlights = const [];
  List<UpdateItem> _updates = const [];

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
            .get<Map<String, dynamic>>('/api/farmer/dashboard'),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final rawMarket = (data['marketPrices'] as List<dynamic>?) ?? const [];
      final rawUpdates = (data['recentUpdates'] as List<dynamic>?) ?? const [];
      final v = (data['village'] ?? '').toString();
      final t = (data['taluka'] ?? '').toString();
      final d = (data['district'] ?? '').toString();
      Map<String, dynamic> weatherData =
          (data['weather'] as Map<String, dynamic>?) ?? const {};

      // When backend reports WEATHER_API_KEY is configured, fetch live weather for the farmer's district.
      if (data['weatherConfigured'] == true) {
        try {
          final weatherRes = await DioClient.instance.guard(
            () => DioClient.instance.dio.get<Map<String, dynamic>>(
              '/api/weather/current',
              queryParameters: d.isNotEmpty ? {'location': d} : null,
            ),
          );
          if (weatherRes.data != null) {
            weatherData = weatherRes.data!;
          }
        } catch (_) {
          // Leave fallback weather state unconfigured/embedded instead of failing the dashboard.
        }
      }
      if (!mounted) return;

      setState(() {
        _farmerName =
            (data['farmer'] ?? AuthStore.instance.user?.name ?? '').toString();
        _village = v;
        _taluka = t;
        _district = d;
        _weather = weatherData;
        _highlights = rawMarket
            .whereType<Map<String, dynamic>>()
            .map(MarketRateItem.fromJson)
            .toList();
        _updates = rawUpdates
            .whereType<Map<String, dynamic>>()
            .map(UpdateItem.fromJson)
            .toList();
        _loading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _firstLoad = false;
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
          code: 'DASHBOARD_ERROR',
          message: 'Unable to load dashboard',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final userName = _farmerName.isNotEmpty
        ? _farmerName
        : (AuthScope.of(context).user?.name ?? l10n.farmerRoleBadge);
    final locationText = [
      _village,
      if (_taluka.isNotEmpty)
        FarmerCatalog.talukaLabel(_taluka, isMarathi: isMarathi),
      if (_district.isNotEmpty)
        FarmerCatalog.districtLabel(_district, isMarathi: isMarathi),
    ].where((s) => s.isNotEmpty).join(' • ');

    return RefreshIndicator(
      color: context.fcPrimary,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          Text(l10n.greeting(userName), style: AppTextStyles.heading(context)),
          if (locationText.isNotEmpty) ...[
            AppSpacing.gapXs,
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 16, color: context.fcMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    locationText,
                    style:
                        AppTextStyles.caption(context, color: context.fcMuted),
                  ),
                ),
              ],
            ),
          ],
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
                : _buildContent(context, l10n, isMarathi),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    final configured = _weather['configured'] == true;
    final temp = (_weather['temperature'] as num?) ?? 0;
    final rainChance = (_weather['rainChance'] as num?) ?? 0;
    final condition = (_weather['condition'] ?? '').toString();
    final advisory = (_weather['advisory'] ?? '').toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weather / Not-configured honest card
        _wrapFirst(
          0,
          FcCard(
            backgroundColor:
                configured ? context.fcPrimaryDeep : context.fcSurfaceMuted,
            borderColor: configured ? context.fcPrimaryDeep : context.fcLine,
            child: configured
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.wb_cloudy_outlined,
                              color: Colors.white),
                          AppSpacing.gapSm,
                          Expanded(
                            child: Text(
                              l10n.weatherCardTitle,
                              style: AppTextStyles.title(context,
                                  color: Colors.white),
                            ),
                          ),
                          FcBadge(
                            label: condition,
                            tone: FcBadgeTone.mint,
                          ),
                        ],
                      ),
                      AppSpacing.gapMd,
                      Row(
                        children: [
                          CountUpText(
                            value: temp,
                            suffix: '°C',
                            style: AppTextStyles.display(context,
                                color: Colors.white),
                          ),
                          AppSpacing.gapLg,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CountUpText(
                                  value: rainChance,
                                  prefix: '🌧 ',
                                  suffix: '%',
                                  style: AppTextStyles.title(context,
                                      color: Colors.white),
                                ),
                                Text(
                                  formatLocaleDigits(
                                    (_weather['wind'] ?? '').toString(),
                                    isMarathi: isMarathi,
                                  ),
                                  style: AppTextStyles.caption(
                                    context,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (advisory.isNotEmpty) ...[
                        AppSpacing.gapSm,
                        Text(
                          advisory,
                          style:
                              AppTextStyles.body(context, color: Colors.white),
                        ),
                      ],
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.cloud_off_rounded, color: context.fcAmberText),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.weatherNotConfigured,
                              style: AppTextStyles.title(context),
                            ),
                            AppSpacing.gapXs,
                            Text(
                              l10n.weatherNotConfiguredDesc,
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
        ),
        AppSpacing.gapLg,
        Text(l10n.quickActions, style: AppTextStyles.title(context)),
        AppSpacing.gapMd,
        _wrapFirst(
          1,
          LayoutBuilder(
            builder: (_, constraints) {
              final width = (constraints.maxWidth - AppSpacing.sm) / 2;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _QuickActionTile(
                    width: width,
                    icon: Icons.storefront_outlined,
                    label: l10n.actionMarket,
                    toneBg: context.fcTintMint,
                    toneFg: context.fcPrimaryDeep,
                    onTap: () => context.go('/farmer/market'),
                  ),
                  _QuickActionTile(
                    width: width,
                    icon: Icons.auto_awesome_outlined,
                    label: l10n.actionAi,
                    toneBg: context.fcTintPurple,
                    toneFg: AppColorTokens.purple,
                    onTap: () => context.go('/farmer/ai'),
                  ),
                  _QuickActionTile(
                    width: width,
                    icon: Icons.how_to_vote_outlined,
                    label: l10n.actionPolls,
                    toneBg: context.fcTintBlue,
                    toneFg: context.fcBlue,
                    onTap: () => context.push('/polls'),
                  ),
                  _QuickActionTile(
                    width: width,
                    icon: Icons.volunteer_activism_outlined,
                    label: l10n.actionFundraising,
                    toneBg: context.fcTintAmber,
                    toneFg: context.fcAmberText,
                    onTap: () => context.push('/fundraising'),
                  ),
                ],
              );
            },
          ),
        ),
        AppSpacing.gapLg,
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.marketHighlights,
                style: AppTextStyles.title(context),
              ),
            ),
            FcGhostButton(
              label: l10n.seeAll,
              onPressed: () => context.go('/farmer/market'),
            ),
          ],
        ),
        AppSpacing.gapSm,
        for (int i = 0; i < _highlights.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _wrapFirst(
              i + 2,
              Hero(
                tag: 'market-${_highlights[i].id}',
                child: Material(
                  type: MaterialType.transparency,
                  child: FcCard(
                    onTap: () => context.push(
                      '/market/${_highlights[i].id}',
                      extra: _highlights[i],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _highlights[i]
                                    .displayCrop(isMarathi: isMarathi),
                                style: AppTextStyles.title(context),
                              ),
                              Text(
                                _highlights[i]
                                    .displayMarket(isMarathi: isMarathi),
                                style: AppTextStyles.caption(
                                  context,
                                  color: context.fcMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CountUpText(
                              value: _highlights[i].avgPrice,
                              prefix: '₹',
                              style: AppTextStyles.title(
                                context,
                                color: context.fcPrimaryDeep,
                              ),
                            ),
                            FcBadge(
                              label: formatLocaleDigits(
                                _highlights[i].changePct,
                                isMarathi: isMarathi,
                              ),
                              tone: _highlights[i].isNegative
                                  ? FcBadgeTone.red
                                  : FcBadgeTone.mint,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        AppSpacing.gapBase,
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.latestUpdates,
                style: AppTextStyles.title(context),
              ),
            ),
            FcGhostButton(
              label: l10n.seeAll,
              onPressed: () => context.go('/farmer/updates'),
            ),
          ],
        ),
        AppSpacing.gapSm,
        for (int i = 0; i < _updates.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _wrapFirst(
              i + 5,
              Hero(
                tag: 'update-${_updates[i].id}',
                child: Material(
                  type: MaterialType.transparency,
                  child: FcCard(
                    onTap: () => context.push(
                      '/updates/${_updates[i].id}',
                      extra: _updates[i],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FcBadge(
                          label: _updates[i]
                              .displayCategory(isMarathi: isMarathi),
                          tone: toneForString(_updates[i].tone),
                        ),
                        AppSpacing.gapSm,
                        Text(
                          _updates[i].displayTitle(isMarathi: isMarathi),
                          style: AppTextStyles.title(context),
                        ),
                        AppSpacing.gapXs,
                        Text(
                          _updates[i].displaySummary(isMarathi: isMarathi),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                            context,
                            color: context.fcMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        AppSpacing.gapMd,
        _wrapFirst(
          8,
          FcCard(
            backgroundColor: context.fcTintPurple,
            borderColor: AppColorTokens.purple.withValues(alpha: 0.25),
            onTap: () => context.go('/farmer/ai'),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColorTokens.purple.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_outlined,
                    color: AppColorTokens.purple,
                  ),
                ),
                AppSpacing.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.farmAiEntryTitle,
                        style: AppTextStyles.title(context),
                      ),
                      AppSpacing.gapXs,
                      Text(
                        l10n.farmAiEntrySubtitle,
                        style: AppTextStyles.caption(
                          context,
                          color: context.fcMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColorTokens.purple,
                ),
              ],
            ),
          ),
        ),
        AppSpacing.gapMd,
        const NeedHelpCard(),
      ],
    );
  }

  Widget _wrapFirst(int index, Widget child) {
    return _firstLoad ? StaggeredReveal(index: index, child: child) : child;
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.toneBg,
    required this.toneFg,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final String label;
  final Color toneBg;
  final Color toneFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: FcCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: toneBg,
                borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
              ),
              child: Icon(icon, size: 20, color: toneFg),
            ),
            AppSpacing.gapSm,
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(
                  context,
                  color: context.fcInk,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
