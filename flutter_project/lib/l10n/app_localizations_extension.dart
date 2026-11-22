import 'package:flutter/material.dart';

import 'package:ezwitti/l10n/app_localizations.dart';

/// Extension to access [AppLocalizations] via [context.l10n] in widgets.
extension AppLocalizationsExtension on BuildContext {
  /// Localizations for the current locale. May be null before first frame.
  AppLocalizations? get l10n => AppLocalizations.of(this);
}
