// AI-assisted change: The single seam between screens and data. On-device mode keeps the demo rules on the phone; live mode signs in with Supabase and calls the Express API.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../features/auth/domain/models/app_role.dart';
import '../../features/meal_sponsorships/domain/models/meal_code.dart';
import '../../features/profile/domain/models/user_profile.dart';
import 'local_backend.dart';
import 'remote_backend.dart';

/// Every action a screen can take. Failures are [FlowFailure] for meal
/// rules and `ApiException` (see api_client.dart) for everything else.
abstract class AppBackend {
  /// True when data comes from the server.
  bool get live;

  /// At start-up: restores a saved session. Returns true when the person is
  /// signed in with a profile, so onboarding can be skipped.
  Future<bool> restore();

  Future<void> signUp({
    required AppRole role,
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<void> signIn({
    required AppRole role,
    required String email,
    required String password,
  });
  Future<void> switchRole(AppRole role);
  Future<void> syncProfile(UserProfile profile);
  Future<void> signOut();
  Future<void> deleteAccount();

  /// Reloads restaurants, stock, allowance, history and the active code.
  Future<void> refresh();

  Future<MealCode> issueGuestCode(int restaurantId, String mealId);

  /// Restaurant staff, after receiving the money at the counter.
  Future<MealCode> confirmSponsorship(int restaurantId, int quantity);

  /// Sponsor scans or types the restaurant's code.
  Future<MealEvent> completeSponsorship(String code, int restaurantId);

  /// Restaurant staff scan or type a guest's code.
  Future<MealEvent> redeemGuestCode(String code, int restaurantId);

  /// Live mode: the event once the other side has scanned [code], else null.
  Future<MealEvent?> checkUsed(MealCode code);

  /// Whether past activity can be cleared from this device.
  bool get canClearHistory;
  Future<void> clearHistory();
}

final appBackendProvider = Provider<AppBackend>(
  (ref) => AppConfig.live ? RemoteBackend(ref) : LocalBackend(ref),
);
