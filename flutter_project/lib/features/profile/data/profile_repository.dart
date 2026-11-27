// AI-assisted change: Stores the profile on the device as JSON in SharedPreferences until accounts move to the server.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._preferences);
  final SharedPreferences _preferences;

  static const key = 'profile';

  UserProfile load() {
    final raw = _preferences.getString(key);
    if (raw == null) return const UserProfile();
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, Object?>
          ? UserProfile.fromJson(decoded)
          : const UserProfile();
    } on FormatException {
      return const UserProfile();
    }
  }

  Future<void> save(UserProfile profile) =>
      _preferences.setString(key, jsonEncode(profile.toJson()));

  /// Removes everything the profile stored. The language choice is a device
  /// setting and is kept.
  Future<void> delete() => _preferences.remove(key);
}
