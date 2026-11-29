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
import '../../shared/widgets/fc_progress.dart';
import '../../shared/widgets/fc_skeleton.dart';

class CampaignItem {
  const CampaignItem({
    required this.id,
    required this.title,
    required this.beneficiary,
    required this.location,
    required this.story,
    required this.goalAmount,
    required this.raisedAmount,
    required this.contributorCount,
    required this.verified,
  });

  factory CampaignItem.fromJson(Map<String, dynamic> json) => CampaignItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        beneficiary: (json['beneficiary'] ?? '').toString(),
        location: (json['location'] ?? '').toString(),
        story: (json['story'] ?? '').toString(),
        goalAmount: (json['goal_amount'] ?? json['goalAmount'] as num?)?.toInt() ?? 0,
        raisedAmount:
            (json['raised_amount'] ?? json['raisedAmount'] as num?)?.toInt() ?? 0,
        contributorCount:
            (json['contributor_count'] ?? json['contributorCount'] as num?)
                    ?.toInt() ??
                0,
        verified: json['verified'] == true,
      );

  final String id;
  final String title;
  final String beneficiary;
  final String location;
  final String story;
  final int goalAmount;
  final int raisedAmount;
  final int contributorCount;
  final bool verified;
}

class FundraisingScreen extends StatefulWidget {
  const FundraisingScreen({super.key});

  @override
  State<FundraisingScreen> createState() => _FundraisingScreenState();
}

class _FundraisingScreenState extends State<FundraisingScreen> {
  bool _loading = true;
  bool _loadingMore = false;
  ApiError? _error;
  List<CampaignItem> _items = const [];
  int _page = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _fetchCampaigns(reset: true);
  }

  Future<void> _fetchCampaigns({required bool reset}) async {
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
          '/api/farmer/campaigns',
          queryParameters: {'page': nextPage, 'page_size': 10},
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final parsed = ((data['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CampaignItem.fromJson)
          .toList();
      setState(() {
        _page = (data['page'] as num?)?.toInt() ?? nextPage;
        _total = (data['total'] as num?)?.toInt() ?? parsed.length;
        _items = reset ? parsed : [..._items, ...parsed];
        _loading = false;
        _loadingMore = false;
      });
    } on ApiError catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = err;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = const ApiError(
          code: 'CAMPAIGNS_ERROR',
          message: 'Failed to load campaigns',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(title: Text(l10n.fundraisingTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _fetchCampaigns(reset: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.pagePadding,
            children: [
              Text(
                l10n.fundraisingSubtitle,
                style: AppTextStyles.body(context, color: context.fcMuted),
              ),
              AppSpacing.gapBase,
              FcLoadSwitcher(
                loading: _loading,
                skeleton: const FcListSkeleton(itemCount: 3),
                child: _error != null && _items.isEmpty
                    ? FcErrorState(
                        message: _error!.localizedMessage(isMarathi: isMarathi),
                        isOffline: _error!.isOffline,
                        onRetry: () => _fetchCampaigns(reset: true),
                      )
                    : _items.isEmpty
                        ? const FcEmptyState(
                            icon: Icons.volunteer_activism_outlined,
                          )
                        : Column(
                            children: [
                              for (int i = 0; i < _items.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                  child: StaggeredReveal(
                                    index: i,
                                    child: FcCard(
                                      onTap: () async {
                                        final updated = await context.push<bool>(
                                          '/campaigns/${_items[i].id}',
                                          extra: _items[i],
                                        );
                                        if (updated == true && mounted) {
                                          _fetchCampaigns(reset: true);
                                        }
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: AppSpacing.sm,
                                            children: [
                                              if (_items[i].verified)
                                                FcBadge(
                                                  label: l10n.verifiedBadge,
                                                  tone: FcBadgeTone.mint,
                                                  icon: Icons.verified_rounded,
                                                ),
                                              FcBadge(
                                                label: FarmerCatalog.talukaLabel(
                                                  _items[i].location,
                                                  isMarathi: isMarathi,
                                                ),
                                                tone: FcBadgeTone.neutral,
                                              ),
                                            ],
                                          ),
                                          AppSpacing.gapSm,
                                          Text(
                                            _items[i].title,
                                            style: AppTextStyles.title(context),
                                          ),
                                          AppSpacing.gapXs,
                                          Text(
                                            _items[i].beneficiary,
                                            style: AppTextStyles.caption(
                                              context,
                                              color: context.fcMuted,
                                            ),
                                          ),
                                          AppSpacing.gapMd,
                                          FcLabeledProgress(
                                            value: _items[i].raisedAmount,
                                            max: _items[i].goalAmount,
                                            leadingText: l10n.raisedOfGoal(
                                              formatIndianNumber(
                                                _items[i].raisedAmount,
                                                isMarathi: isMarathi,
                                              ),
                                              formatIndianNumber(
                                                _items[i].goalAmount,
                                                isMarathi: isMarathi,
                                              ),
                                            ),
                                            trailingText: l10n.contributorsCount(
                                              formatIndianNumber(
                                                _items[i].contributorCount,
                                                isMarathi: isMarathi,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              if (_items.length < _total)
                                FcSecondaryButton(
                                  label: _loadingMore
                                      ? l10n.loadingMore
                                      : l10n.loadMore,
                                  onPressed: _loadingMore
                                      ? null
                                      : () => _fetchCampaigns(reset: false),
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
