import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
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

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      NotificationItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        message: (json['message'] ?? '').toString(),
        read: json['read'] == true,
      );

  final String id;
  final String title;
  final String message;
  final bool read;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;
  bool _loadingMore = false;
  ApiError? _error;
  List<NotificationItem> _items = const [];
  int _page = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _fetch(reset: true);
  }

  Future<void> _fetch({required bool reset}) async {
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
          '/api/notifications',
          queryParameters: {'page': nextPage, 'page_size': 20},
        ),
      );
      if (!mounted) return;
      final data = res.data ?? <String, dynamic>{};
      final parsed = ((data['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(NotificationItem.fromJson)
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
          code: 'NOTIF_ERROR',
          message: 'Failed to load notifications',
        );
      });
    }
  }

  Future<void> _markRead(String id) async {
    try {
      await DioClient.instance.guard(
        () => DioClient.instance.dio.patch<dynamic>(
          '/api/notifications/$id/read',
        ),
      );
      await _fetch(reset: true);
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    try {
      await DioClient.instance.guard(
        () => DioClient.instance.dio.post<dynamic>(
          '/api/notifications/read-all',
        ),
      );
      await _fetch(reset: true);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (_items.any((n) => !n.read))
            TextButton(
              onPressed: _markAllRead,
              child: Text(
                l10n.markAllRead,
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _fetch(reset: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.pagePadding,
            children: [
              FcLoadSwitcher(
                loading: _loading,
                skeleton: const FcListSkeleton(itemCount: 4),
                child: _error != null && _items.isEmpty
                    ? FcErrorState(
                        message: _error!.localizedMessage(isMarathi: isMarathi),
                        isOffline: _error!.isOffline,
                        onRetry: () => _fetch(reset: true),
                      )
                    : _items.isEmpty
                        ? const FcEmptyState(
                            icon: Icons.notifications_none_rounded,
                          )
                        : Column(
                            children: [
                              for (int i = 0; i < _items.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  child: StaggeredReveal(
                                    index: i,
                                    child: FcCard(
                                      backgroundColor: _items[i].read
                                          ? context.fcSurface
                                          : context.fcTintMint,
                                      onTap: _items[i].read
                                          ? null
                                          : () => _markRead(_items[i].id),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _items[i].title,
                                                  style: AppTextStyles.title(
                                                    context,
                                                  ),
                                                ),
                                              ),
                                              if (!_items[i].read)
                                                FcBadge(
                                                  label: l10n.unreadBadge,
                                                  icon: Icons
                                                      .mark_email_unread_outlined,
                                                  tone: FcBadgeTone.mint,
                                                ),
                                            ],
                                          ),
                                          AppSpacing.gapXs,
                                          Text(
                                            _items[i].message,
                                            style: AppTextStyles.body(
                                              context,
                                              color: context.fcMuted,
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
                                      : () => _fetch(reset: false),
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
