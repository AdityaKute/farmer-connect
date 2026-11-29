import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/auth/auth_store.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/fc_material_localizations.dart';
import 'core/motion/reduced_motion_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await AppSettingsController.instance.load();
  await AuthStore.instance.restoreSession();

  runApp(const FarmerConnectApp());
}

class FarmerConnectApp extends StatefulWidget {
  const FarmerConnectApp({super.key, this.initialLocation});

  final String? initialLocation;

  @override
  State<FarmerConnectApp> createState() => _FarmerConnectAppState();
}

class _FarmerConnectAppState extends State<FarmerConnectApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(
      auth: AuthStore.instance,
      settings: AppSettingsController.instance,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsController.instance;
    return AppSettingsScope(
      controller: settings,
      child: AuthScope(
        store: AuthStore.instance,
        child: ListenableBuilder(
          listenable: settings,
          builder: (ctx, _) {
            final brightness = MediaQuery.platformBrightnessOf(ctx);
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: systemOverlayForBrightness(brightness),
              child: MaterialApp.router(
                title: 'Farmer Connect',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(reducedMotion: settings.reducedMotion),
                darkTheme: AppTheme.dark(reducedMotion: settings.reducedMotion),
                themeMode: ThemeMode.system,
                locale: settings.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: FcLocalizations.delegates,
                routerConfig: _router,
              ),
            );
          },
        ),
      ),
    );
  }
}
