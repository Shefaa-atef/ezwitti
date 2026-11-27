// AI-assisted change: Build-time settings that switch the app between on-device demo data and the live Supabase + Express backend.
//
// TODO(setup): to use the real backend, copy config/dart_defines.example.json
// to config/dart_defines.json (git-ignored), fill in the values, and run
//   flutter run --dart-define-from-file=config/dart_defines.json
// Without these values the app runs entirely on the device (demo data).

abstract final class AppConfig {
  /// Supabase project URL (Project Settings -> API).
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase publishable (anon) key. Safe to ship in the app.
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// The Express API. Android emulators reach the laptop at http://10.0.2.2:3000.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// True when the app should sign in with Supabase and use the API.
  static bool get live =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
