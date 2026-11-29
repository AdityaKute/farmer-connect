import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Persists farmer language selection (`mr` default, `en`) and in-app reduced-motion
/// preference, combining seamlessly with `MediaQuery.disableAnimationsOf`.
class AppSettingsController extends ChangeNotifier {
  AppSettingsController._();

  static final AppSettingsController instance = AppSettingsController._();
  static const _storage = FlutterSecureStorage();
  static const _localeKey = 'fc_locale';
  static const _reducedMotionKey = 'fc_reduced_motion';
  static const _languageSelectedKey = 'fc_language_selected';

  /// Allows deterministic widget & unit tests without native platform channels.
  static bool useMemoryOnly = false;

  Locale _locale = const Locale('mr');
  bool _reducedMotion = false;
  bool _languageSelected = false;
  bool _initialized = false;

  Locale get locale => _locale;
  bool get isMarathi => _locale.languageCode == 'mr';
  bool get reducedMotion => _reducedMotion;
  bool get languageSelected => _languageSelected;
  bool get initialized => _initialized;

  Future<void> load() async {
    if (_initialized) return;
    if (!useMemoryOnly) {
      try {
        final code = await _storage.read(key: _localeKey);
        final reduced = await _storage.read(key: _reducedMotionKey);
        final selected = await _storage.read(key: _languageSelectedKey);
        if (code == 'en' || code == 'mr') {
          _locale = Locale(code!);
        }
        _reducedMotion = reduced == 'true';
        _languageSelected = selected == 'true';
      } catch (_) {
        // Ignore storage read error cleanly and fall back to defaults.
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> setLocale(String languageCode, {bool markSelected = true}) async {
    final normalized = languageCode == 'en' ? 'en' : 'mr';
    final changed =
        _locale.languageCode != normalized || (markSelected && !_languageSelected);
    _locale = Locale(normalized);
    if (markSelected) _languageSelected = true;

    if (!useMemoryOnly) {
      try {
        await _storage.write(key: _localeKey, value: normalized);
        if (markSelected) {
          await _storage.write(key: _languageSelectedKey, value: 'true');
        }
      } catch (_) {}
    }

    if (changed) notifyListeners();
  }

  Future<void> setReducedMotion(bool value) async {
    if (_reducedMotion == value) return;
    _reducedMotion = value;
    if (!useMemoryOnly) {
      try {
        await _storage.write(
          key: _reducedMotionKey,
          value: value ? 'true' : 'false',
        );
      } catch (_) {}
    }
    notifyListeners();
  }

  void resetForTest({
    Locale locale = const Locale('mr'),
    bool reducedMotion = false,
    bool languageSelected = false,
  }) {
    _locale = locale;
    _reducedMotion = reducedMotion;
    _languageSelected = languageSelected;
    _initialized = true;
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettingsController> {
  const AppSettingsScope({
    super.key,
    required AppSettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppSettingsController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(scope != null, 'AppSettingsScope not found in widget tree');
    return scope!.notifier!;
  }

  static AppSettingsController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>()
        ?.notifier;
  }
}

/// Evaluates both OS accessibility `disableAnimations` and the in-app setting.
bool isMotionReduced(BuildContext context) {
  final systemReduced = MediaQuery.disableAnimationsOf(context);
  final appReduced = AppSettingsScope.maybeOf(context)?.reducedMotion ?? false;
  return systemReduced || appReduced;
}
