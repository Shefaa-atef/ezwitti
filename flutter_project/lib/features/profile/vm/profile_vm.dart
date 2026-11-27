// AI-assisted change: Riverpod view model for the profile; screens change details, notifications and privacy only through it.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/user_profile.dart';
import '../providers/profile_providers.dart';

class ProfileVm extends Notifier<UserProfile> {
  @override
  UserProfile build() => ref.watch(profileRepositoryProvider).load();

  Future<void> _set(UserProfile next) async {
    state = next;
    await ref.read(profileRepositoryProvider).save(next);
  }

  Future<void> saveDetails({
    required String name,
    required String phone,
    required String email,
  }) => _set(
    state.copyWith(name: name.trim(), phone: phone.trim(), email: email.trim()),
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
