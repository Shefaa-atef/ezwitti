// AI-assisted change: Keeps restaurant and menu data independent of Flutter widgets, with map coordinates and JSON readers for the API.
import 'dart:math' as math;

class Meal {
  const Meal({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.image,
    this.available = true,
  });
  final String id, nameAr, nameEn, descriptionAr, descriptionEn, image;
  final bool available;
  String name(String language) => language == 'ar' ? nameAr : nameEn;
  String description(String language) =>
      language == 'ar' ? descriptionAr : descriptionEn;

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    id: json['id'] as String,
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    descriptionAr: json['descriptionAr'] as String? ?? '',
    descriptionEn: json['descriptionEn'] as String? ?? '',
    image: assetForImageKey(json['image'] as String?),
    available: json['available'] as bool? ?? true,
  );
}

/// The API stores image keys such as `storefront.png`; the app bundles them
/// under assets/images/.
String assetForImageKey(String? key) => key == null || key.isEmpty
    ? 'assets/images/jordanian-table.png'
    : 'assets/images/$key';

/// Until the app reads the device location, distances are measured from
/// downtown Amman.
// TODO(location): use the person's position once location permission exists.
const ammanCentre = (latitude: 31.9539, longitude: 35.9106);

double distanceKmFrom(double latitude, double longitude) {
  const earthKm = 6371.0;
  double radians(double degrees) => degrees * math.pi / 180;
  final dLat = radians(latitude - ammanCentre.latitude);
  final dLng = radians(longitude - ammanCentre.longitude);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(radians(ammanCentre.latitude)) *
          math.cos(radians(latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  final km = 2 * earthKm * math.asin(math.sqrt(a));
  return (km * 10).round() / 10;
}

class Restaurant {
  const Restaurant({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.areaAr,
    required this.areaEn,
    required this.price,
    required this.image,
    required this.distanceKm,
    required this.meals,
    required this.latitude,
    required this.longitude,
    this.original = false,
    this.open = true,
  });
  final int id;
  final String nameAr, nameEn, areaAr, areaEn, image;
  final double price, distanceKm;

  /// WGS84 position used to place the restaurant on the map.
  final double latitude, longitude;
  final bool original, open;
  final List<Meal> meals;
  String name(String language) => language == 'ar' ? nameAr : nameEn;
  String area(String language) => language == 'ar' ? areaAr : areaEn;

  /// Reads a restaurant from the API (`toRestaurantResponse` in the backend).
  factory Restaurant.fromJson(Map<String, dynamic> json) {
    final latitude = (json['latitude'] as num).toDouble();
    final longitude = (json['longitude'] as num).toDouble();
    return Restaurant(
      id: (json['id'] as num).toInt(),
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
      areaAr: json['areaAr'] as String,
      areaEn: json['areaEn'] as String,
      price: (json['price'] as num).toDouble(),
      image: assetForImageKey(json['image'] as String?),
      distanceKm: distanceKmFrom(latitude, longitude),
      latitude: latitude,
      longitude: longitude,
      meals: [
        for (final meal in json['meals'] as List? ?? const [])
          Meal.fromJson(meal as Map<String, dynamic>),
      ],
      original: json['original'] as bool? ?? false,
      open: json['open'] as bool? ?? true,
    );
  }
}
