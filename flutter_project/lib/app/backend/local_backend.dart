// AI-assisted change: On-device mode: wraps the existing local meal rules and profile storage, so the app works fully without any server or keys.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/models/app_role.dart';
import '../../features/meal_sponsorships/domain/models/meal_code.dart';
import '../../features/meal_sponsorships/providers/meal_flow_providers.dart';
import '../../features/profile/domain/models/user_profile.dart';
import '../../features/profile/providers/profile_providers.dart';
import 'app_backend.dart';

class LocalBackend implements AppBackend {
  LocalBackend(this.ref);
  final Ref ref;

  @override
  bool get live => false;

  @override
  Future<bool> restore() async => false;

  @override
  Future<void> signUp({
    required AppRole role,
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    // The password is checked by the form only; nothing stores it.
    await ref
        .read(profileProvider.notifier)
        .saveDetails(name: name, phone: phone, email: email);
    ref.read(mealFlowProvider.notifier).chooseRole(role);
  }

  @override
  Future<void> signIn({
    required AppRole role,
    required String email,
    required String password,
  }) async {
    final profile = ref.read(profileProvider);
    if (profile.email.isEmpty) {
      await ref
          .read(profileProvider.notifier)
          .saveDetails(name: profile.name, phone: profile.phone, email: email);
    }
    ref.read(mealFlowProvider.notifier).chooseRole(role);
  }

  @override
  Future<void> switchRole(AppRole role) async =>
      ref.read(mealFlowProvider.notifier).chooseRole(role);

  @override
  Future<void> syncProfile(UserProfile profile) async {}

  @override
  Future<void> signOut() async => ref.read(mealFlowProvider.notifier).signOut();

  @override
  Future<void> deleteAccount() async {
    await ref.read(profileProvider.notifier).delete();
    ref.read(mealFlowProvider.notifier).signOut();
  }

  @override
  Future<void> refresh() async {}

  @override
  Future<MealCode> issueGuestCode(int restaurantId, String mealId) async =>
      ref.read(mealFlowProvider.notifier).issueGuestCode(restaurantId, mealId);

  @override
  Future<MealCode> confirmSponsorship(int restaurantId, int quantity) async =>
      ref
          .read(mealFlowProvider.notifier)
          .activateSponsorship(restaurantId, quantity, paymentReceived: true);

  @override
  Future<MealEvent> completeSponsorship(String code, int restaurantId) async =>
      ref
          .read(mealFlowProvider.notifier)
          .completeSponsorshipByShortCode(code, restaurantId);

  @override
  Future<MealEvent> redeemGuestCode(String code, int restaurantId) async => ref
      .read(mealFlowProvider.notifier)
      .redeemGuestByShortCode(code, restaurantId);

  @override
  Future<MealEvent?> checkUsed(MealCode code) async => null;

  @override
  bool get canClearHistory => true;

  @override
  Future<void> clearHistory() async =>
      ref.read(mealFlowProvider.notifier).clearHistory();
}
