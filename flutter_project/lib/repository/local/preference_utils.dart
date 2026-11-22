import 'package:shared_preferences/shared_preferences.dart';

/// Wrapper around [SharedPreferences] for type-safe get/set and optional init.
/// Call [init] before first use (e.g. in main/bootstrap) so synchronous getters work.
class PreferenceUtils {
  static Future<SharedPreferences> get _instance async =>
      _prefsInstance ??= await SharedPreferences.getInstance();
  static SharedPreferences? _prefsInstance;

  /// Initialize prefs. Call from main/bootstrap (e.g. before [runApp]) so [getString]/[getBool]/etc. work.
  static Future<SharedPreferences> init() {
    return _instance;
  }

  static String getString(String key, [String? defValue]) {
    return _prefsInstance?.getString(key) ?? defValue ?? '';
  }

  static Future<bool> setString(String key, String value) async {
    final prefs = await _instance;
    return prefs.setString(key, value);
  }

  static bool getBool(String key, [bool? defValue]) {
    return _prefsInstance?.getBool(key) ?? defValue ?? false;
  }

  static Future<bool> setBool(String key, bool value) async {
    final prefs = await _instance;
    return prefs.setBool(key, value);
  }

  static int getInt(String key, [int? defValue]) {
    return _prefsInstance?.getInt(key) ?? defValue ?? 0;
  }

  static Future<bool> setInt(String key, int value) async {
    final prefs = await _instance;
    return prefs.setInt(key, value);
  }

  static double getDouble(String key, [double? defValue]) {
    return _prefsInstance?.getDouble(key) ?? defValue ?? 0.0;
  }

  static Future<bool> setDouble(String key, double value) async {
    final prefs = await _instance;
    return prefs.setDouble(key, value);
  }

  static Future<void> clearPreferences() async {
    await _prefsInstance?.clear();
  }

  static Future<bool> removeKey(String key) async {
    final prefs = await _instance;
    return prefs.remove(key);
  }
}
