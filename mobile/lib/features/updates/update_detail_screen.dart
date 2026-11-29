import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/api/api_error.dart';
import '../../core/api/dio_client.dart';
import '../../core/config/farmer_catalog.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../../shared/animations/skeleton_shimmer.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/fc_badge.dart';
import '../../shared/widgets/fc_card.dart';
import '../../shared/widgets/fc_skeleton.dart';
import 'updates_models.dart';
import 'updates_screen.dart';

class UpdateDetailScreen extends StatefulWidget {
  const UpdateDetailScreen({
    super.key,
    required this.updateId,
    this.item,
  });

  final String updateId;
  final UpdateItem? item;

  @override
  State<UpdateDetailScreen> createState() => _UpdateDetailScreenState();
}

class _UpdateDetailScreenState extends State<UpdateDetailScreen> {
  UpdateItem? _item;
  bool _loading = true;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    if (_item != null) {
      _loading = false;
    } else {
      _fetchDetail();
    }
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await DioClient.instance.guard(
        () => DioClient.instance.dio.get<Map<String, dynamic>>(
          '/api/farmer/updates/${widget.updateId}',
        ),
      );
      if (!mounted) return;
      final raw = res.data ?? <String, dynamic>{};
      final jsonMap = (raw['update'] as Map<String, dynamic>?) ?? raw;
      setState(() {
        _item = UpdateItem.fromJson(jsonMap);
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
          code: 'UPDATE_DETAIL_ERROR',
          message: 'Unable to load update',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final update = _item;

    return Scaffold(
      backgroundColor: context.fcBackground,
      appBar: AppBar(title: Text(l10n.navUpdates)),
      body: SafeArea(
        child: FcLoadSwitcher(
          loading: _loading,
          skeleton: const Padding(
            padding: AppSpacing.pagePadding,
            child: FcListSkeleton(itemCount: 1),
          ),
          child: SingleChildScrollView(
            padding: AppSpacing.pagePadding,
            child: _error != null && update == null
                ? FcErrorState(
                    message: _error!.localizedMessage(isMarathi: isMarathi),
                    isOffline: _error!.isOffline,
                    onRetry: _fetchDetail,
                  )
                : update == null
                    ? FcErrorState(
                        message: l10n.errorGeneric,
                        onRetry: _fetchDetail,
                      )
                    : Hero(
                        tag: 'update-${update.id}',
                        child: Material(
                          type: MaterialType.transparency,
                          child: FcCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (update.imageUrl != null &&
                                    update.imageUrl!.isNotEmpty) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppRadiusTokens.sm,
                                    ),
                                    child: CachedNetworkImage(
                                      imageUrl: update.imageUrl!,
                                      height: 180,
                                      width: double.infinity,
                                      memCacheWidth: 720,
                                      memCacheHeight: 360,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) =>
                                          const SkeletonShimmer(
                                        height: 180,
                                        radius: AppRadiusTokens.sm,
                                      ),
                                      errorWidget: (_, __, ___) => Container(
                                        height: 180,
                                        color: context.fcSurfaceMuted,
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          color: context.fcMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  AppSpacing.gapBase,
                                ],
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    FcBadge(
                                      label: update.displayCategory(
                                        isMarathi: isMarathi,
                                      ),
                                      tone: toneForString(update.tone),
                                    ),
                                    if (update.urgent)
                                      FcBadge(
                                        label: l10n.urgentBadge,
                                        tone: FcBadgeTone.red,
                                        icon: Icons.warning_amber_rounded,
                                      ),
                                  ],
                                ),
                                AppSpacing.gapMd,
                                Text(
                                  update.displayTitle(isMarathi: isMarathi),
                                  style: AppTextStyles.heading(context),
                                ),
                                AppSpacing.gapXs,
                                Text(
                                  FarmerCatalog.districtLabel(
                                    update.location,
                                    isMarathi: isMarathi,
                                  ),
                                  style: AppTextStyles.caption(
                                    context,
                                    color: context.fcMuted,
                                  ),
                                ),
                                AppSpacing.gapBase,
                                Text(
                                  update.displaySummary(isMarathi: isMarathi),
                                  style: AppTextStyles.body(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
          ),
        ),
      ),
    );
  }
}
