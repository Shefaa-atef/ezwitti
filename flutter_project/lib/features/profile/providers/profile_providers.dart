// AI-assisted change: Resolves the staff branch from the live profile or the fixed on-device demo branch.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../di/locator.dart';
import '../../../core/config/app_config.dart';
import '../data/profile_repository.dart';
import '../domain/models/user_profile.dart';
import '../vm/profile_vm.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(locator<SharedPreferences>()),
);

final profileProvider = NotifierProvider<ProfileVm, UserProfile>(ProfileVm.new);

final staffRestaurantIdProvider = Provider<int?>((ref) {
  if (!AppConfig.live) return 1;
  return ref.watch(profileProvider.select((profile) => profile.restaurantId));
});
