// AI-assisted change: Resolves supported locales and persists explicit language
// choices through the preferences instance supplied at startup.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ezwitti/core/base/base_view_model.dart';
import 'package:ezwitti/l10n/app_localizations.dart';
import 'package:ezwitti/repository/local/preference_keys.dart';

class LanguageVm extends BaseViewModel {
  LanguageVm(this._preferences, {Iterable<Locale>? deviceLocales})
    : _locale = _initialLocale(
        _preferences.getString(PreferenceKeys.language),
        deviceLocales ?? ui.PlatformDispatcher.instance.locales,
      );

  final SharedPreferences _preferences;
  Locale _locale;
  Locale get locale => _locale;

  bool get isEnLanguage => _locale.languageCode == 'en';

  static Locale _initialLocale(String? saved, Iterable<Locale> deviceLocales) {
    final savedLocale = _supportedLocale(saved);
    if (savedLocale != null) return savedLocale;

    for (final locale in deviceLocales) {
      final match = _supportedLocale(locale.languageCode);
      if (match != null) return match;
    }
    return const Locale('en');
  }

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
