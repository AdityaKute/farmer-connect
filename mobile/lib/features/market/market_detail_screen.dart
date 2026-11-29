import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/animations/count_up.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import 'market_models.dart';

class MarketDetailScreen extends StatefulWidget {
  const MarketDetailScreen({
    super.key,
    required this.rateId,
    this.initialRate,
  });

  final String rateId;
  final MarketRateItem? initialRate;

  @override
  State<MarketDetailScreen> createState() => _MarketDetailScreenState();
}

class _MarketDetailScreenState extends State<MarketDetailScreen> {
  MarketRateItem? _rate;
  List<PriceHistoryPoint> _points = const [];
  String _range = '7d';
  bool _loading = true;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _rate = widget.initialRate;
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.get<Map<String, dynamic>>(
          '/api/farmer/market-rates/${widget.rateId}/history',
          queryParameters: {'range': _range},
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final rawRate = data['rate'];
      final rawPoints = (data['points'] as List<dynamic>?) ?? const [];
      setState(() {
        if (rawRate is Map<String, dynamic>) {
          _rate = MarketRateItem.fromJson(rawRate);
        }
        _points = rawPoints
            .whereType<Map<String, dynamic>>()
            .map(PriceHistoryPoint.fromJson)
            .toList();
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
          code: 'HISTORY_FAILED',
          message: 'Failed to load price history',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final reduced = isMotionReduced(context);
    final rate = _rate;

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(
        title: Text(rate?.displayCrop(isMarathi: isMarathi) ?? l10n.navMarket),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadHistory,
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              if (rate != null)
                Hero(
                  tag: 'market-${rate.id}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: FcCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rate.displayMarket(isMarathi: isMarathi),
                            style: AppTextStyles.title(context),
                          ),
                          Builder(
                            builder: (_) {
                              final placeText = [
                                FarmerCatalog.talukaLabel(
                                  rate.taluka,
                                  isMarathi: isMarathi,
                                ),
                                FarmerCatalog.districtLabel(
                                  rate.district,
                                  isMarathi: isMarathi,
                                ),
                              ].join(', ');
                              return Text(
                                placeText,
                                style: AppTextStyles.caption(
                                  context,
                                  color: context.fcMuted,
                                ),
                              );
                            },
                          ),
                          AppSpacing.gapMd,
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              CountUpText(
                                value: rate.avgPrice,
                                prefix: '₹',
                                style: AppTextStyles.display(
                                  context,
                                  color: context.fcPrimaryDeep,
                                ),
                              ),
                              AppSpacing.gapSm,
                              Text(
                                l10n.perQuintal,
                                style: AppTextStyles.caption(
                                  context,
                                  color: context.fcMuted,
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.gapMd,
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FcBadge(
                                label: formatLocaleDigits(
                                  rate.changePct,
                                  isMarathi: isMarathi,
                                ),
                                tone: rate.isNegative
                                    ? FcBadgeTone.red
                                    : FcBadgeTone.mint,
                              ),
                              if (rate.verified)
                                FcBadge(
                                  label: l10n.verifiedBadge,
                                  tone: FcBadgeTone.blue,
                                ),
                              FcBadge(
                                label: l10n.priceRange(
                                  formatIndianNumber(
                                    rate.minPrice,
                                    isMarathi: isMarathi,
                                  ),
                                  formatIndianNumber(
                                    rate.maxPrice,
                                    isMarathi: isMarathi,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              AppSpacing.gapBase,
              FcCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.priceTrend,
                            style: AppTextStyles.title(context),
                          ),
                        ),
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: '7d',
                              label: Text(l10n.priceHistory7d),
                            ),
                            ButtonSegment(
                              value: '30d',
                              label: Text(l10n.priceHistory30d),
                            ),
                          ],
                          selected: {_range},
                          onSelectionChanged: (sel) {
                            setState(() => _range = sel.first);
                            _loadHistory();
                          },
                        ),
                      ],
                    ),
                    AppSpacing.gapBase,
                    FcLoadSwitcher(
                      loading: _loading,
                      skeleton: const SizedBox(
                        height: 210,
                        child: FcListSkeleton(itemCount: 1),
                      ),
                      child: _error != null
                          ? FcErrorState(
                              message:
                                  _error!.localizedMessage(isMarathi: isMarathi),
                              isOffline: _error!.isOffline,
                              onRetry: _loadHistory,
                            )
                          : SizedBox(
                              height: 220,
                              child: _points.isEmpty
                                  ? Center(child: Text(l10n.emptyTitle))
                                  : LineChart(
                                      LineChartData(
                                        gridData: const FlGridData(show: true),
                                        borderData: FlBorderData(show: false),
                                        titlesData: FlTitlesData(
                                          topTitles: const AxisTitles(
                                            sideTitles:
                                                SideTitles(showTitles: false),
                                          ),
                                          rightTitles: const AxisTitles(
                                            sideTitles:
                                                SideTitles(showTitles: false),
                                          ),
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              interval: 1,
                                              getTitlesWidget: (val, meta) {
                                                final idx = val.toInt();
                                                if (idx < 0 ||
                                                    idx >= _points.length) {
                                                  return const SizedBox.shrink();
                                                }
                                                return Padding(
                                                  padding: const EdgeInsets.only(
                                                    top: 6,
                                                  ),
                                                  child: Text(
                                                    formatLocaleDigits(
                                                      _points[idx].label,
                                                      isMarathi: isMarathi,
                                                    ),
                                                    style: AppTextStyles.caption(
                                                      context,
                                                      color: context.fcMuted,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        lineBarsData: [
                                          LineChartBarData(
                                            isCurved: true,
                                            barWidth: 3,
                                            color: context.fcPrimary,
                                            dotData: const FlDotData(show: true),
                                            belowBarData: BarAreaData(
                                              show: true,
                                              color: context.fcPrimary
                                                  .withValues(alpha: 0.14),
                                            ),
                                            spots: [
                                              for (int i = 0;
                                                  i < _points.length;
                                                  i++)
                                                FlSpot(
                                                  i.toDouble(),
                                                  _points[i].price,
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      duration: AppMotion.resolveDuration(
                                        AppMotion.standard,
                                        reduced,
                                      ),
                                    ),
                            ),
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
