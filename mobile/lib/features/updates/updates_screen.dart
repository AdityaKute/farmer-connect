import 'dart:async';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_buttons.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import 'updates_models.dart';

class UpdatesScreen extends StatefulWidget {
  const UpdatesScreen({super.key});

  @override
  State<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;
  CancelToken? _cancelToken;

  List<UpdateItem> _items = const [];
  String _category = 'सर्व';
  bool _loading = true;
  bool _loadingMore = false;
  bool _firstLoad = true;
  ApiError? _error;
  int _page = 1;
  int _total = 0;

  static const _categories = [
    'सर्व',
    'बाजारभाव',
    'हवामान',
    'योजना',
    'पीक सल्ला',
  ];

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _fetchUpdates(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _cancelToken?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_loading || _loadingMore || _items.length >= _total) return;
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 160) {
      _fetchUpdates(reset: false);
    }
  }

  Future<void> _fetchUpdates({required bool reset}) async {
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
          '/api/farmer/updates',
          cancelToken: token,
          queryParameters: {
            'page': nextPage,
            'page_size': 10,
            if (_category != 'सर्व') 'category': _category,
            if (_searchCtrl.text.trim().isNotEmpty) 'q': _searchCtrl.text.trim(),
          },
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final parsed = ((data['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(UpdateItem.fromJson)
          .toList();

      setState(() {
        _page = (data['page'] as num?)?.toInt() ?? nextPage;
        _total = (data['total'] as num?)?.toInt() ?? parsed.length;
        _items = reset ? parsed : [..._items, ...parsed];
        _loading = false;
        _loadingMore = false;
      });
      if (reset) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _firstLoad = false;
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
          code: 'UPDATES_ERROR',
          message: 'Unable to fetch updates',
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
      onRefresh: () => _fetchUpdates(reset: true),
      child: ListView(
        controller: _scrollCtrl,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: [
          Text(l10n.navUpdates, style: AppTextStyles.heading(context)),
          AppSpacing.gapMd,
          TextField(
            controller: _searchCtrl,
            onChanged: (_) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), () {
                if (mounted) _fetchUpdates(reset: true);
              });
            },
            decoration: InputDecoration(
              hintText: l10n.searchUpdates,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        _fetchUpdates(reset: true);
                      },
                    )
                  : null,
            ),
          ),
          AppSpacing.gapMd,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(
                      cat == 'सर्व'
                          ? l10n.allFilter
                          : FarmerCatalog.updateCategoryLabel(
                              cat,
                              isMarathi: isMarathi,
                            ),
                    ),
                    selected: _category == cat,
                    onSelected: (_) {
                      setState(() => _category = cat);
                      _fetchUpdates(reset: true);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          AppSpacing.gapBase,
          FcLoadSwitcher(
            loading: _loading,
            skeleton: const FcListSkeleton(itemCount: 4),
            child: _buildList(context, l10n, isMarathi),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    AppLocalizations l10n,
    bool isMarathi,
  ) {
    if (_error != null && _items.isEmpty) {
      return FcErrorState(
        message: _error!.localizedMessage(isMarathi: isMarathi),
        isOffline: _error!.isOffline,
        onRetry: () => _fetchUpdates(reset: true),
      );
    }

    if (_items.isEmpty) {
      return FcEmptyState(
        icon: Icons.newspaper_outlined,
        actionLabel: l10n.retryAction,
        onAction: () => _fetchUpdates(reset: true),
      );
    }

    final hasMore = _items.length < _total;

    return Column(
      children: [
        for (int i = 0; i < _items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _firstLoad
                ? StaggeredReveal(
                    index: i,
                    child: _UpdateCard(
                      item: _items[i],
                      l10n: l10n,
                      onTap: () => context.push(
                        '/updates/${_items[i].id}',
                        extra: _items[i],
                      ),
                    ),
                  )
                : _UpdateCard(
                    item: _items[i],
                    l10n: l10n,
                    onTap: () => context.push(
                      '/updates/${_items[i].id}',
                      extra: _items[i],
                    ),
                  ),
          ),
        if (hasMore)
          FcSecondaryButton(
            label: _loadingMore ? l10n.loadingMore : l10n.loadMore,
            onPressed: _loadingMore ? null : () => _fetchUpdates(reset: false),
          ),
      ],
    );
  }
}

FcBadgeTone toneForString(String tone) => switch (tone) {
      'amber' => FcBadgeTone.amber,
      'blue' => FcBadgeTone.blue,
      'purple' => FcBadgeTone.purple,
      'red' => FcBadgeTone.red,
      _ => FcBadgeTone.mint,
    };

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({
    required this.item,
    required this.l10n,
    required this.onTap,
  });

  final UpdateItem item;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    return Hero(
      tag: 'update-${item.id}',
      child: Material(
        type: MaterialType.transparency,
        child: FcCard(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  FcBadge(
                    label: item.displayCategory(isMarathi: isMarathi),
                    tone: toneForString(item.tone),
                  ),
                  if (item.urgent)
                    FcBadge(
                      label: l10n.urgentBadge,
                      tone: FcBadgeTone.red,
                      icon: Icons.warning_amber_rounded,
                    ),
                ],
              ),
              AppSpacing.gapSm,
              Text(
                item.displayTitle(isMarathi: isMarathi),
                style: AppTextStyles.title(context),
              ),
              AppSpacing.gapXs,
              Text(
                item.displaySummary(isMarathi: isMarathi),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(context, color: context.fcMuted),
              ),
              AppSpacing.gapSm,
              Text(
                FarmerCatalog.districtLabel(
                  item.location,
                  isMarathi: isMarathi,
                ),
                style: AppTextStyles.caption(context, color: context.fcMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
