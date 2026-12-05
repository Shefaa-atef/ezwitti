// AI-assisted change: Live mode: Supabase email sign-in plus the Express API. After every sign-in or action it reloads profile, restaurants, history and the active code into the same state the screens already watch.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../di/locator.dart';
import '../../features/auth/domain/models/app_role.dart';
import '../../features/meal_sponsorships/domain/models/meal_code.dart';
import '../../features/meal_sponsorships/providers/meal_flow_providers.dart';
import '../../features/profile/domain/models/user_profile.dart';
import '../../features/profile/providers/profile_providers.dart';
import '../../features/restaurants/data/restaurant_repository.dart';
import '../../repository/remote/network/api_client.dart';
import 'app_backend.dart';

class RemoteBackend implements AppBackend {
  RemoteBackend(this.ref);
  final Ref ref;

  ApiClient get _api => locator<ApiClient>();
  GoTrueClient get _auth => Supabase.instance.client.auth;
  ApiRestaurantRepository get _catalog =>
      ref.read(restaurantRepositoryProvider) as ApiRestaurantRepository;

  @override
  bool get live => true;

  @override
  Future<bool> restore() async {
    if (_auth.currentSession == null) return false;
    try {
      await refresh();
      return true;
    } on ApiException catch (error) {
      // Signed in but no profile yet: onboarding creates it.
      if (error.code == 'profileMissing') return false;
      if (error.code == 'unauthorized') {
        await _auth.signOut();
        return false;
      }
      rethrow;
    }
  }

  @override
  Future<void> signUp({
    required AppRole role,
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await _guardAuth(
      () => _auth.signUp(email: email.trim(), password: password),
    );
    if (response.session == null) {
      // TODO(setup): turn off "Confirm email" in Supabase for the demo.
      throw const ApiException('confirmEmail');
    }
    await _putProfile(
      role: role,
      name: name,
      phone: phone,
      profile: ref.read(profileProvider),
    );
    await refresh();
  }

  @override
  Future<void> signIn({
    required AppRole role,
    required String email,
    required String password,
  }) async {
    await _guardAuth(
      () => _auth.signInWithPassword(email: email.trim(), password: password),
    );
    Map<String, dynamic>? me;
    try {
      me = await _api.get('/api/me') as Map<String, dynamic>;
    } on ApiException catch (error) {
      if (error.code != 'profileMissing') rethrow;
    }
    // The role picked in onboarding wins, as on-device.
    if (me == null || me['role'] != role.apiName) {
      await _putProfile(
        role: role,
        name: me?['fullName'] as String? ?? ref.read(profileProvider).name,
        phone: me?['phone'] as String? ?? ref.read(profileProvider).phone,
        profile: ref.read(profileProvider),
      );
    }
    await refresh();
  }

  @override
  Future<void> switchRole(AppRole role) async {
    final profile = ref.read(profileProvider);
    await _putProfile(
      role: role,
      name: profile.name,
      phone: profile.phone,
      profile: profile,
    );
    await refresh();
  }

  @override
  Future<void> syncProfile(UserProfile profile) async {
    final role = ref.read(mealFlowProvider).role;
    if (role == null || _auth.currentSession == null) return;
    await _putProfile(
      role: role,
      name: profile.name,
      phone: profile.phone,
      profile: profile,
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException {
      // Already signed out on the server; finish locally.
    }
    ref.read(mealFlowProvider.notifier).signOut();
  }

  @override
  Future<void> deleteAccount() async {
    await _api.delete('/api/me');
    try {
      await _auth.signOut();
    } on AuthException {
      // The account no longer exists; the local session is cleared anyway.
    }
    await ref.read(profileProvider.notifier).delete();
    ref.read(mealFlowProvider.notifier).signOut();
  }

  @override
  Future<void> refresh() async {
    final me = await _api.get('/api/me') as Map<String, dynamic>;
    final role = AppRoleApi.fromApi(me['role'] as String);
    final restaurants = (await _api.get('/api/restaurants') as List)
        .cast<Map<String, dynamic>>();
    final history = [
      for (final item in await _api.get('/api/history') as List)
        MealEvent.fromJson(item as Map<String, dynamic>),
    ];
    MealCode? active;
    if (role == AppRole.guest) {
      final body =
          await _api.get('/api/meal-codes/active') as Map<String, dynamic>;
      final code = body['code'];
      if (code is Map<String, dynamic>) active = MealCode.fromJson(code);
    }
    _catalog
      ..replace(restaurants)
      ..allowancePerPeriod = (me['allowancePerPeriod'] as num?)?.toInt() ?? 2;
    await ref.read(profileProvider.notifier).replace(_profileFrom(me));
    ref
        .read(mealFlowProvider.notifier)
        .applyServer(
          role: role,
          inventory: _catalog.initialInventory,
          allowance: (me['allowanceLeft'] as num?)?.toInt() ?? 0,
          history: history,
          guestCode: active,
          clearGuest: active == null,
        );
  }

  @override
  Future<MealCode> issueGuestCode(int restaurantId, String mealId) async {
    final code = MealCode.fromJson(
      await _api.post('/api/meal-codes', {
            'restaurantId': restaurantId,
            'mealId': mealId,
          })
          as Map<String, dynamic>,
    );
    ref.read(mealFlowProvider.notifier).applyServer(guestCode: code);
    return code;
  }

  @override
  Future<MealCode> confirmSponsorship(int restaurantId, int quantity) async {
    final code = MealCode.fromJson(
      await _api.post('/api/sponsorships/confirmations', {
            'quantity': quantity,
            'paymentReceived': true,
          })
          as Map<String, dynamic>,
    );
    ref.read(mealFlowProvider.notifier).applyServer(sponsorCode: code);
    return code;
  }

  @override
  Future<MealEvent> completeSponsorship(String code, int restaurantId) =>
      _record('/api/sponsorships/complete', code);

  @override
  Future<MealEvent> redeemGuestCode(String code, int restaurantId) =>
      _record('/api/redemptions', code);

  Future<MealEvent> _record(String path, String code) async {
    final event = MealEvent.fromJson(
      await _api.post(path, {'code': code}) as Map<String, dynamic>,
    );
    await refresh();
    return event;
  }

  @override
  Future<MealEvent?> checkUsed(MealCode code) async {
    final json =
        await _api.get('/api/meal-codes/${code.id}') as Map<String, dynamic>;
    final usedAt = json['usedAt'] as String?;
    if (usedAt == null) return null;
    await refresh();
    return MealEvent(
      purpose: code.purpose,
      restaurantId: code.restaurantId,
      quantity: code.quantity,
      date: DateTime.parse(usedAt).toLocal(),
      mealId: code.mealId,
    );
  }

  // History is the server's record; allowance depends on it.
  @override
  bool get canClearHistory => false;

  @override
  Future<void> clearHistory() async {}

  Future<void> _putProfile({
    required AppRole role,
    required String name,
    required String phone,
    required UserProfile profile,
  }) => _api.put('/api/me', {
    'role': role.apiName,
    'fullName': name.trim(),
    'phone': phone.trim(),
    'notifications': {
      'codes': profile.notifyCodes,
      'activity': profile.notifyActivity,
      'nearby': profile.notifyNearby,
    },
    'privacy': {
      'giveAnonymously': profile.giveAnonymously,
      'shareFirstName': profile.shareFirstName,
    },
  });

  UserProfile _profileFrom(Map<String, dynamic> me) {
    final notifications = me['notifications'] as Map<String, dynamic>? ?? {};
    final privacy = me['privacy'] as Map<String, dynamic>? ?? {};
    return UserProfile(
      name: me['fullName'] as String? ?? '',
      phone: me['phone'] as String? ?? '',
      email: me['email'] as String? ?? _auth.currentUser?.email ?? '',
      restaurantId: (me['restaurantId'] as num?)?.toInt(),
      notifyCodes: notifications['codes'] as bool? ?? true,
      notifyActivity: notifications['activity'] as bool? ?? true,
      notifyNearby: notifications['nearby'] as bool? ?? false,
      giveAnonymously: privacy['giveAnonymously'] as bool? ?? true,
      shareFirstName: privacy['shareFirstName'] as bool? ?? false,
    );
  }

  /// Turns Supabase Auth failures into ApiException codes the screens know.
  static Future<T> _guardAuth<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthRetryableFetchException {
      throw const ApiException('offline');
    } on AuthException catch (error) {
      throw ApiException(switch (error.code) {
        'invalid_credentials' => 'invalidCredentials',
        'user_already_exists' || 'email_exists' => 'emailInUse',
        'weak_password' => 'weakPassword',
        'email_not_confirmed' => 'confirmEmail',
        'over_request_rate_limit' ||
        'over_email_send_rate_limit' => 'tooManyRequests',
        _ => 'authFailed',
      });
    }
  }
}
