// AI-assisted change: Composes the profile repository from the app-wide preferences and exposes the profile view model.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../di/locator.dart';
import '../data/profile_repository.dart';
import '../domain/models/user_profile.dart';
import '../vm/profile_vm.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(locator<SharedPreferences>()),
);

final profileProvider = NotifierProvider<ProfileVm, UserProfile>(ProfileVm.new);
