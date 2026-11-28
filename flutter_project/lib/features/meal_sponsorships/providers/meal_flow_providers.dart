// AI-assisted change: Lets Riverpod own meal-flow state while GetIt supplies the restaurant repository (on-device or API-backed).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/locator.dart';
import '../../restaurants/data/restaurant_repository.dart';
import '../vm/meal_flow_vm.dart';

final restaurantRepositoryProvider = Provider<RestaurantRepository>(
  (ref) => locator<RestaurantRepository>(),
);
final mealClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final mealFlowProvider = NotifierProvider<MealFlowVm, MealFlowState>(
  MealFlowVm.new,
);
