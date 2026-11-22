// AI-assisted change: Starts new installations in Arabic while preserving explicit saved language choices.

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ezwitti/core/base/base_view_model.dart';
import 'package:ezwitti/l10n/app_localizations.dart';
import 'package:ezwitti/repository/local/preference_keys.dart';

class LanguageVm extends BaseViewModel {
  LanguageVm(this._preferences)
    : _locale =
          _supportedLocale(_preferences.getString(PreferenceKeys.language)) ??
          const Locale('ar');

  final SharedPreferences _preferences;
  Locale _locale;
  Locale get locale => _locale;

  bool get isEnLanguage => _locale.languageCode == 'en';

  static Locale? _supportedLocale(String? languageCode) {
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == languageCode) return locale;
    }
    return null;
  }

  Future<void> changeLanguage(String languageCode) async {
    final selected = _supportedLocale(languageCode);
    if (selected == null || isDisposed) return;

    if (selected != _locale) {
      _locale = selected;
      notifyListeners();
    }
    await _preferences.setString(
      PreferenceKeys.language,
      selected.languageCode,
    );
  }
}
