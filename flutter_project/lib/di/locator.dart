// AI-assisted change: Registers preferences, localization and the shared illustrative restaurant repository.

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/bootstrap/preference_bootstrap.dart';
import '../l10n/language_vm/language_vm.dart';
import '../features/restaurants/data/demo_restaurant_repository.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  final preferences = await PreferenceBootstrap.initialize();
  final languageVm = LanguageVm(preferences);

  locator.registerSingleton<SharedPreferences>(preferences);
  locator.registerLazySingleton<DemoRestaurantRepository>(
    DemoRestaurantRepository.new,
  );
  locator.registerSingleton<LanguageVm>(
    languageVm,
    dispose: (viewModel) => viewModel.dispose(),
  );
}
