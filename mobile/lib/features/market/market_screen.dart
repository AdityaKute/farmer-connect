import 'package:dio/dio.dart';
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
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import 'market_models.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, this.initialCrop});

  final String? initialCrop;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _scrollCtrl = ScrollController();
  CancelToken? _cancelToken;

  List<MarketRateItem> _items = const [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _animateFirstLoad = true;
  ApiError? _error;
  int _page = 1;
  int _total = 0;
  static const int _pageSize = 10;

  late String _selectedCrop;
  String _selectedDistrict = 'सर्व';
  String _selectedTaluka = 'सर्व';

  static const _crops = ['सर्व', 'सोयाबीन', 'कांदा', 'कापूस', 'तूर', 'ऊस', 'गहू'];
  static const _districts = ['सर्व', 'Ahmednagar', 'Nashik', 'Pune', 'Latur'];
  static const _talukasByDistrict = <String, List<String>>{
    'सर्व': ['सर्व'],
    'Ahmednagar': ['सर्व', 'Rahuri', 'Sangamner', 'Shrirampur'],
    'Nashik': ['सर्व', 'Niphad', 'Lasalgaon', 'Sinnar'],
    'Pune': ['सर्व', 'Baramati', 'Junnar'],
    'Latur': ['सर्व', 'Ausa', 'Latur'],
  };

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCrop ?? 'सर्व';
    _scrollCtrl.addListener(_onScroll);
    _fetchRates(reset: true);
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_loading || _loadingMore || _items.length >= _total) return;
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 160) {
      _fetchRates(reset: false);
    }
  }

  Future<void> _fetchRates({required bool reset}) async {
    _cancelToken?.cancel();
    final token = CancelToken();
    _cancelToken = token;

    final nextPage = reset ? 1 : _page + 1;
    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });

    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.get<Map<String, dynamic>>(
          '/api/farmer/market-rates',
          cancelToken: token,
          queryParameters: {
            'page': nextPage,
            'page_size': _pageSize,
            if (_selectedCrop != 'सर्व') 'crop': _selectedCrop,
            if (_selectedDistrict != 'सर्व') 'district': _selectedDistrict,
            if (_selectedTaluka != 'सर्व') 'taluka': _selectedTaluka,
          },
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final rawItems = (data['items'] as List<dynamic>?) ?? const [];
      final parsed = rawItems
          .whereType<Map<String, dynamic>>()
          .map(MarketRateItem.fromJson)
          .toList();

      setState(() {
        _page = (data['page'] as num?)?.toInt() ?? nextPage;
        _total = (data['total'] as num?)?.toInt() ?? parsed.length;
        _items = reset ? parsed : [..._items, ...parsed];
        _loading = false;
        _loadingMore = false;
        _error = null;
      });
      if (reset) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _animateFirstLoad = false;
        });
      }
    } on ApiError catch (err) {
      if (!mounted || token.isCancelled) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = err;
      });
    } catch (_) {
      if (!mounted || token.isCancelled) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = const ApiError(
          code: 'LOAD_FAILED',
          message: 'Failed to load market prices',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final talukas = _talukasByDistrict[_selectedDistrict] ?? const ['सर्व'];
    final activeTaluka =
        talukas.contains(_selectedTaluka) ? _selectedTaluka : 'सर्व';

    return RefreshIndicator(
      color: context.fcPrimary,
      onRefresh: () => _fetchRates(reset: true),
      child: ListView(
        controller: _scrollCtrl,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          Text(l10n.navMarket, style: AppTextStyles.heading(context)),
          AppSpacing.gapMd,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _crops.map((crop) {
                final selected = _selectedCrop == crop;
                final labelText = crop == 'सर्व'
                    ? l10n.allFilter
                    : FarmerCatalog.cropsDisplay(crop, isMarathi: isMarathi);
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(labelText),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _selectedCrop = crop);
                      _fetchRates(reset: true);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          AppSpacing.gapMd,
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedDistrict,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.filterDistrict),
                  items: _districts
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(
                              d == 'सर्व'
                                  ? l10n.allFilter
                                  : FarmerCatalog.districtLabel(
                                      d,
                                      isMarathi: isMarathi,
                                    ),
                            ),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _selectedDistrict = v;
                      _selectedTaluka = 'सर्व';
                    });
                    _fetchRates(reset: true);
                  },
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: activeTaluka,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.filterTaluka),
                  items: talukas
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t == 'सर्व'
                                  ? l10n.allFilter
                                  : FarmerCatalog.talukaLabel(
                                      t,
                                      isMarathi: isMarathi,
                                    ),
                            ),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _selectedTaluka = v);
                    _fetchRates(reset: true);
                  },
                ),
              ),
            ],
          ),
          AppSpacing.gapBase,
          FcLoadSwitcher(
            loading: _loading,
            skeleton: const FcListSkeleton(itemCount: 5),
            child: _buildBody(context, l10n, isMarathi),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    if (_error != null && _items.isEmpty) {
      return FcErrorState(
        message: _error!.localizedMessage(isMarathi: isMarathi),
        isOffline: _error!.isOffline,
        onRetry: () => _fetchRates(reset: true),
      );
    }

    if (_items.isEmpty) {
      return FcEmptyState(
        icon: Icons.storefront_outlined,
        actionLabel: l10n.retryAction,
        onAction: () => _fetchRates(reset: true),
      );
    }

    final hasMore = _items.length < _total;

    return Column(
      children: [
        for (int i = 0; i < _items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _animateFirstLoad
                ? StaggeredReveal(
                    index: i,
                    child: _MarketRateCard(
                      item: _items[i],
                      isMarathi: isMarathi,
                      l10n: l10n,
                      onTap: () => context.push(
                        '/market/${_items[i].id}',
                        extra: _items[i],
                      ),
                    ),
                  )
                : _MarketRateCard(
                    item: _items[i],
                    isMarathi: isMarathi,
                    l10n: l10n,
                    onTap: () => context.push(
                      '/market/${_items[i].id}',
                      extra: _items[i],
                    ),
                  ),
          ),
        if (hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: FcSecondaryButton(
              label: _loadingMore ? l10n.loadingMore : l10n.loadMore,
              onPressed: _loadingMore ? null : () => _fetchRates(reset: false),
            ),
          ),
      ],
    );
  }
}

class _MarketRateCard extends StatelessWidget {
  const _MarketRateCard({
    required this.item,
    required this.isMarathi,
    required this.l10n,
    required this.onTap,
  });

  final MarketRateItem item;
  final bool isMarathi;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'market-${item.id}',
      child: Material(
        type: MaterialType.transparency,
        child: FcCard(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.displayCrop(isMarathi: isMarathi),
                          style: AppTextStyles.title(context),
                        ),
                        AppSpacing.gapXs,
                        Builder(
                          builder: (_) {
                            final subtitle = [
                              item.displayMarket(isMarathi: isMarathi),
                              '${FarmerCatalog.talukaLabel(item.taluka, isMarathi: isMarathi)}, ${FarmerCatalog.districtLabel(item.district, isMarathi: isMarathi)}',
                            ].join(' • ');
                            return Text(
                              subtitle,
                              style: AppTextStyles.caption(
                                context,
                                color: context.fcMuted,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapSm,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupees(item.avgPrice, isMarathi: isMarathi),
                        style: AppTextStyles.heading(
                          context,
                          color: context.fcPrimaryDeep,
                        ),
                      ),
                      Text(
                        l10n.perQuintal,
                        style: AppTextStyles.caption(
                          context,
                          color: context.fcMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              AppSpacing.gapMd,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FcBadge(
                    label: formatLocaleDigits(
                      item.changePct,
                      isMarathi: isMarathi,
                    ),
                    tone: item.isNegative ? FcBadgeTone.red : FcBadgeTone.mint,
                    icon: item.isNegative
                        ? Icons.trending_down_rounded
                        : Icons.trending_up_rounded,
                  ),
                  if (item.verified)
                    FcBadge(
                      label: l10n.verifiedBadge,
                      tone: FcBadgeTone.blue,
                      icon: Icons.verified_rounded,
                    ),
                  Text(
                    l10n.priceRange(
                      formatIndianNumber(item.minPrice, isMarathi: isMarathi),
                      formatIndianNumber(item.maxPrice, isMarathi: isMarathi),
                    ),
                    style: AppTextStyles.caption(context, color: context.fcMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
