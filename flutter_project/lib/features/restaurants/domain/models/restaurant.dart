// AI-assisted change: Keeps restaurant and menu data independent of Flutter widgets, with map coordinates, each branch's own currency (JOD or OMR), distances computed from coordinates, and JSON readers for the API.
import 'dart:math' as math;

/// Currency a branch is paid in. Branches can be in different countries, so
/// every amount is shown in its restaurant's own currency.
enum Currency {
  /// Jordanian dinar. Shown with two decimals, as the app always has.
  jod(decimalDigits: 2),

  /// Omani rial. Shown with three decimals, as on the Samail menu (0.400).
  omr(decimalDigits: 3);

  const Currency({required this.decimalDigits});
  final int decimalDigits;
}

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

class Restaurant {
  const Restaurant({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.areaAr,
    required this.areaEn,
    required this.price,
    required this.image,
    required this.meals,
    required this.latitude,
    required this.longitude,
    this.currency = Currency.jod,
    this.original = false,
    this.open = true,
  });
  final int id;
  final String nameAr, nameEn, areaAr, areaEn, image;

  /// Price of one sponsored meal, in [currency].
  final double price;
  final Currency currency;

  /// WGS84 position used to place the restaurant on the map.
  final double latitude, longitude;
  final bool original, open;
  final List<Meal> meals;
  String name(String language) => language == 'ar' ? nameAr : nameEn;
  String area(String language) => language == 'ar' ? areaAr : areaEn;

  /// Reads a restaurant from the API (`toRestaurantResponse` in the backend).
  /// The API does not send a currency yet, so live restaurants show JOD.
  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
    id: (json['id'] as num).toInt(),
    nameAr: json['nameAr'] as String,
    nameEn: json['nameEn'] as String,
    areaAr: json['areaAr'] as String,
    areaEn: json['areaEn'] as String,
    price: (json['price'] as num).toDouble(),
    image: assetForImageKey(json['image'] as String?),
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    meals: [
      for (final meal in json['meals'] as List? ?? const [])
        Meal.fromJson(meal as Map<String, dynamic>),
    ],
    currency: json['currency'] == 'omr' ? Currency.omr : Currency.jod,
    original: json['original'] as bool? ?? false,
    open: json['open'] as bool? ?? true,
  );

  /// Great-circle (haversine) distance in kilometres from a point.
  double distanceKmFrom(double fromLatitude, double fromLongitude) {
    const earthRadiusKm = 6371.0;
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(latitude - fromLatitude);
    final dLng = rad(longitude - fromLongitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(fromLatitude)) *
            math.cos(rad(latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
