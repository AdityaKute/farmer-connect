import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';

Future<T?> showFcBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.fcSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadiusTokens.lg)),
    ),
    builder: (sheetCtx) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.sm,
            AppSpacing.base,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetCtx.fcLine,
                    borderRadius: BorderRadius.circular(AppRadiusTokens.pill),
                  ),
                ),
              ),
              AppSpacing.gapMd,
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: AppTextStyles.title(sheetCtx)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.touchMin,
                      minHeight: AppSpacing.touchMin,
                    ),
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
              AppSpacing.gapSm,
              builder(sheetCtx),
            ],
          ),
        ),
      );
    },
  );
}
