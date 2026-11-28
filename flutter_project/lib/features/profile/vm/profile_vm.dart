// AI-assisted change: Riverpod view model for the profile; screens change details, notifications and privacy only through it. In live mode each change is also sent to the API.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend/app_backend.dart';
import '../domain/models/user_profile.dart';
import '../providers/profile_providers.dart';

class ProfileVm extends Notifier<UserProfile> {
  @override
  UserProfile build() => ref.watch(profileRepositoryProvider).load();

  /// Stores [next] on the device, then sends it to the server in live mode.
  /// Switch changes keep the local value if the network fails (they are sent
  /// with the next save); saving personal details reports the failure.
  Future<void> _set(UserProfile next, {bool reportSyncErrors = false}) async {
    state = next;
    await ref.read(profileRepositoryProvider).save(next);
    try {
      await ref.read(appBackendProvider).syncProfile(next);
    } catch (_) {
      if (reportSyncErrors) rethrow;
    }
  }

  /// Takes the server's copy after sign-in, without sending it back.
  Future<void> replace(UserProfile profile) async {
    state = profile;
    await ref.read(profileRepositoryProvider).save(profile);
  }

  Future<void> saveDetails({
    required String name,
    required String phone,
    required String email,
  }) => _set(
    state.copyWith(name: name.trim(), phone: phone.trim(), email: email.trim()),
    reportSyncErrors: true,
  );

  Future<void> setNotifyCodes(bool value) =>
      _set(state.copyWith(notifyCodes: value));
  Future<void> setNotifyActivity(bool value) =>
      _set(state.copyWith(notifyActivity: value));
  Future<void> setNotifyNearby(bool value) =>
      _set(state.copyWith(notifyNearby: value));
  Future<void> setGiveAnonymously(bool value) =>
      _set(state.copyWith(giveAnonymously: value));
  Future<void> setShareFirstName(bool value) =>
      _set(state.copyWith(shareFirstName: value));

  /// Deletes the stored profile and returns to the private defaults.
  Future<void> delete() async {
    await ref.read(profileRepositoryProvider).delete();
    state = const UserProfile();
  }
}
