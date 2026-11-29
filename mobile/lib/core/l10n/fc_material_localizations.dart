import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'app_localizations.dart';

/// Unified localization delegates supporting both Marathi (`mr`) and English (`en`)
/// on Flutter 3.50+ (`material_ui` & `cupertino_ui` + `GlobalWidgetsLocalizations`).
abstract final class FcLocalizations {
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    AppLocalizations.delegate,
    _FcMaterialLocalizationsDelegate(),
    _FcCupertinoLocalizationsDelegate(),
    GlobalWidgetsLocalizations.delegate,
  ];
}

class _FcMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _FcMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'mr' || locale.languageCode == 'en';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    if (locale.languageCode == 'mr') {
      return SynchronousFuture<MaterialLocalizations>(
        const _MarathiMaterialLocalizations(),
      );
    }
    return DefaultMaterialLocalizations.load(locale);
  }

  @override
  bool shouldReload(_FcMaterialLocalizationsDelegate old) => false;
}

class _MarathiMaterialLocalizations extends DefaultMaterialLocalizations {
  const _MarathiMaterialLocalizations();

  @override
  String get okButtonLabel => 'ठीक आहे';

  @override
  String get cancelButtonLabel => 'रद्द करा';

  @override
  String get closeButtonLabel => 'बंद करा';

  @override
  String get closeButtonTooltip => 'बंद करा';

  @override
  String get backButtonTooltip => 'मागे जा';

  @override
  String get searchFieldLabel => 'शोधा';
}

class _FcCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _FcCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'mr' || locale.languageCode == 'en';

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return DefaultCupertinoLocalizations.load(locale);
  }

  @override
  bool shouldReload(_FcCupertinoLocalizationsDelegate old) => false;
}
