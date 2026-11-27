// AI-assisted change: Defines the three public account experiences without adding an administrator role, and their names in the API.
enum AppRole { sponsor, guest, restaurant }

/// The role as the API and database spell it (`app_role` enum).
extension AppRoleApi on AppRole {
  String get apiName => name;

  static AppRole fromApi(String value) => AppRole.values.byName(value);
}
