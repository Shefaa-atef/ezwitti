// AI-assisted change: One interface for restaurant data: on-device demo data, or a catalog loaded from the API.
import '../domain/models/restaurant.dart';

abstract class RestaurantRepository {
  List<Restaurant> get restaurants;
  Map<int, int> get initialInventory;
  int get initialAllowance;
  Restaurant find(int id) => restaurants.firstWhere((r) => r.id == id);
}

/// Restaurants loaded from `GET /api/restaurants`. Replaced as a whole on
/// every refresh; screens rebuild through the meal-flow state.
class ApiRestaurantRepository extends RestaurantRepository {
  List<Restaurant> _restaurants = const [];
  Map<int, int> _inventory = const {};
  int _allowance = 2;

  @override
  List<Restaurant> get restaurants => _restaurants;
  @override
  Map<int, int> get initialInventory => _inventory;
  @override
  int get initialAllowance => _allowance;

  bool get loaded => _restaurants.isNotEmpty;

  void replace(List<Map<String, dynamic>> json) {
    _restaurants = [for (final item in json) Restaurant.fromJson(item)];
    _inventory = {
      for (final item in json)
        (item['id'] as num).toInt(): (item['available'] as num?)?.toInt() ?? 0,
    };
  }

  set allowancePerPeriod(int value) => _allowance = value;
}
