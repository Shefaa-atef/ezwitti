import 'package:shared_preferences/shared_preferences.dart';

import 'package:ezwitti/repository/local/preference_utils.dart';

class PreferenceBootstrap {
  PreferenceBootstrap._();

  static Future<SharedPreferences> initialize() {
    return PreferenceUtils.init();
  }
}
