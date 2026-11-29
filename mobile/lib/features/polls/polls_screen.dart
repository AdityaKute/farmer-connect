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
import '../../shared/widgets/fc_toast.dart';

class PollOptionItem {
  const PollOptionItem({
    required this.id,
    required this.label,
    required this.votes,
  });

  factory PollOptionItem.fromJson(Map<String, dynamic> json) => PollOptionItem(
        id: (json['id'] ?? '').toString(),
        label: (json['label'] ?? '').toString(),
        votes: (json['votes'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String label;
  final int votes;
}

class PollItem {
  const PollItem({
    required this.id,
    required this.question,
    required this.district,
    required this.daysLeft,
    required this.closed,
    required this.voted,
    required this.totalVotes,
    required this.options,
    this.selectedOptionId,
  });

  factory PollItem.fromJson(Map<String, dynamic> json) {
    final rawOpts = (json['options'] as List<dynamic>?) ?? const [];
    return PollItem(
      id: (json['id'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      district: (json['district'] ?? '').toString(),
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
      closed: json['closed'] == true,
      voted: json['voted'] == true,
      selectedOptionId: json['selectedOptionId']?.toString(),
      totalVotes: (json['totalVotes'] as num?)?.toInt() ?? 0,
      options: rawOpts
          .whereType<Map<String, dynamic>>()
          .map(PollOptionItem.fromJson)
          .toList(),
    );
  }

  final String id;
  final String question;
  final String district;
  final int daysLeft;
  final bool closed;
  final bool voted;
  final String? selectedOptionId;
  final int totalVotes;
  final List<PollOptionItem> options;
}

class PollsScreen extends StatefulWidget {
  const PollsScreen({super.key});

  @override
  State<PollsScreen> createState() => _PollsScreenState();
}

class _PollsScreenState extends State<PollsScreen> {
  bool _loading = true;
  bool _loadingMore = false;
  ApiError? _error;
  List<PollItem> _items = const [];
  final Map<String, String> _pendingChoices = {};
  String? _submittingPollId;
  int _page = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _fetchPolls(reset: true);
  }

  Future<void> _fetchPolls({required bool reset}) async {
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
          '/api/farmer/polls',
          queryParameters: {'page': nextPage, 'page_size': 10},
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final parsed = ((data['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PollItem.fromJson)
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
        _error = const ApiError(code: 'POLLS_ERROR', message: 'Failed to load polls');
      });
    }
  }

  Future<void> _submitVote(PollItem poll) async {
    final chosen = _pendingChoices[poll.id];
    if (chosen == null) return;
    setState(() => _submittingPollId = poll.id);
    try {
      await DioClient.instance.guard(
        () => DioClient.instance.dio.post<Map<String, dynamic>>(
          '/api/farmer/polls/${poll.id}/vote',
          data: {'optionId': chosen},
        ),
      );
      await _fetchPolls(reset: true);
    } on ApiError catch (err) {
      if (mounted) {
        FcToast.show(
          context,
          err.localizedMessage(isMarathi: AppSettingsScope.of(context).isMarathi),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _submittingPollId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(title: Text(l10n.pollsTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _fetchPolls(reset: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.pagePadding,
            children: [
              Text(
                l10n.pollsSubtitle,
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
                        onRetry: () => _fetchPolls(reset: true),
                      )
                    : _items.isEmpty
                        ? const FcEmptyState(icon: Icons.how_to_vote_outlined)
                        : Column(
                            children: [
                              for (int i = 0; i < _items.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                  child: StaggeredReveal(
                                    index: i,
                                    child: _buildPollCard(context, _items[i], l10n),
                                  ),
                                ),
                              if (_items.length < _total)
                                FcSecondaryButton(
                                  label: _loadingMore ? l10n.loadingMore : l10n.loadMore,
                                  onPressed: _loadingMore
                                      ? null
                                      : () => _fetchPolls(reset: false),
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

  Widget _buildPollCard(
    BuildContext context,
    PollItem poll,
    AppLocalizations l10n,
  ) {
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final showResults = poll.voted || poll.closed;
    final selected = poll.selectedOptionId ?? _pendingChoices[poll.id];

    return FcCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              FcBadge(
                label: FarmerCatalog.districtLabel(
                  poll.district,
                  isMarathi: isMarathi,
                ),
                tone: FcBadgeTone.blue,
              ),
              if (poll.closed)
                FcBadge(label: l10n.pollClosed, tone: FcBadgeTone.red)
              else if (poll.voted)
                FcBadge(label: l10n.votedBadge, tone: FcBadgeTone.mint)
              else
                FcBadge(
                  label: l10n.daysLeft(
                    formatIndianNumber(poll.daysLeft, isMarathi: isMarathi),
                  ),
                  tone: FcBadgeTone.amber,
                ),
            ],
          ),
          AppSpacing.gapSm,
          Text(poll.question, style: AppTextStyles.title(context)),
          AppSpacing.gapMd,
          for (final opt in poll.options)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: showResults
                  ? Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: opt.id == poll.selectedOptionId
                            ? context.fcTintMint
                            : context.fcSurfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
                      ),
                      child: FcLabeledProgress(
                        value: opt.votes,
                        max: poll.totalVotes > 0 ? poll.totalVotes : 1,
                        leadingText: opt.label,
                        trailingText: l10n.optionVotesSummary(
                          formatLocaleDigits(
                            poll.totalVotes > 0
                                ? ((opt.votes / poll.totalVotes) * 100).round()
                                : 0,
                            isMarathi: isMarathi,
                          ),
                          formatIndianNumber(opt.votes, isMarathi: isMarathi),
                        ),
                      ),
                    )
                  : InkWell(
                      onTap: () =>
                          setState(() => _pendingChoices[poll.id] = opt.id),
                      borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.touchMin,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selected == opt.id
                                ? context.fcPrimary
                                : context.fcLine,
                            width: selected == opt.id ? 1.8 : 1,
                          ),
                          color: selected == opt.id
                              ? context.fcTintMint
                              : context.fcSurface,
                          borderRadius:
                              BorderRadius.circular(AppRadiusTokens.sm),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected == opt.id
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: selected == opt.id
                                  ? context.fcPrimary
                                  : context.fcMuted,
                            ),
                            AppSpacing.gapSm,
                            Expanded(
                              child: Text(
                                opt.label,
                                style: AppTextStyles.body(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          if (!showResults) ...[
            AppSpacing.gapSm,
            FcPrimaryButton(
              label: l10n.voteButton,
              loading: _submittingPollId == poll.id,
              onPressed: _pendingChoices[poll.id] == null
                  ? null
                  : () => _submitVote(poll),
            ),
          ] else ...[
            AppSpacing.gapXs,
            Text(
              l10n.totalVotes(
                formatIndianNumber(poll.totalVotes, isMarathi: isMarathi),
              ),
              style: AppTextStyles.caption(context, color: context.fcMuted),
            ),
          ],
        ],
      ),
    );
  }
}
