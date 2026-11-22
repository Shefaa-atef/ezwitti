/// Generic preference key names. Add app-specific keys in a separate file or extend here.
/// Tokens are stored via [TokenStorage] (secure), not here.
abstract final class PreferenceKeys {
  PreferenceKeys._();

  /// Saved locale code (e.g. 'en', 'ar').
  static const String language = 'language';

  /// Whether onboarding/first-open flow has been completed.
  static const String isFirstOpen = 'isFirstOpen';

  /// Last known Firebase Cloud Messaging token.
  static const String fcmToken = 'fcmToken';

  /// Basic persisted auth flag for startup decisions.
  static const String isLoggedIn = 'isLoggedIn';
}
