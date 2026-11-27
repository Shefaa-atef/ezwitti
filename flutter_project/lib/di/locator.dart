// AI-assisted change: Registers preferences, localization and the restaurant repository; in live mode also starts Supabase and the API client.

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app/bootstrap/preference_bootstrap.dart';
import '../core/config/app_config.dart';
import '../l10n/language_vm/language_vm.dart';
import '../features/restaurants/data/demo_restaurant_repository.dart';
import '../features/restaurants/data/restaurant_repository.dart';
import '../repository/remote/network/api_client.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  final preferences = await PreferenceBootstrap.initialize();
  final languageVm = LanguageVm(preferences);

  locator.registerSingleton<SharedPreferences>(preferences);
  locator.registerSingleton<LanguageVm>(
    languageVm,
    dispose: (viewModel) => viewModel.dispose(),
  );

  if (AppConfig.live) {
    // Restores a saved session, so a returning user skips onboarding.
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
    locator.registerSingleton<RestaurantRepository>(ApiRestaurantRepository());
    locator.registerSingleton<ApiClient>(
      ApiClient(
        baseUrl: AppConfig.apiBaseUrl,
        token: () => Supabase.instance.client.auth.currentSession?.accessToken,
      ),
    );
  } else {
    locator.registerLazySingleton<RestaurantRepository>(
      DemoRestaurantRepository.new,
    );
  }
}
