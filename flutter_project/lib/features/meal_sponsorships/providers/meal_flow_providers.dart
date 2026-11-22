// AI-assisted change: Lets Riverpod own meal-flow state while GetIt supplies the shared demo repository.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/locator.dart';
import '../../restaurants/data/demo_restaurant_repository.dart';
import '../vm/meal_flow_vm.dart';

final restaurantRepositoryProvider = Provider<DemoRestaurantRepository>(
  (ref) => locator<DemoRestaurantRepository>(),
);
final mealClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final mealFlowProvider = NotifierProvider<MealFlowVm, MealFlowState>(
  MealFlowVm.new,
);
