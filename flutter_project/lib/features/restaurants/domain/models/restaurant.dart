// Clean version (HEAD) of restaurant.dart with correct definitions and without conflict markers.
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

/// Helper for image assets.
String assetForImageKey(String? key) =>
    (key == null || key.isEmpty) ? 'assets/images/jordanian-table.png' : 'assets/images/$key';

/// Central reference point (downtown Amman) for distance calculations.
const ammanCentre = (latitude: 31.9539, longitude: 35.9106);

double distanceKmFrom(double latitude, double longitude) {
  const earthKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(latitude - ammanCentre.latitude);
  final dLng = rad(longitude - ammanCentre.longitude);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(ammanCentre.latitude)) *
          math.cos(rad(latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  final km = 2 * earthKm * math.asin(math.sqrt(a));
  return (km * 10).round() / 10;
}

class Restaurant {
  /// Creates a Restaurant from API JSON. Added to satisfy compilation.
  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        id: (json['id'] as num).toInt(),
        nameAr: json['nameAr'] as String,
        nameEn: json['nameEn'] as String,
        areaAr: json['areaAr'] as String,
        areaEn: json['areaEn'] as String,
        price: (json['price'] as num).toDouble(),
        image: assetForImageKey(json['image'] as String?),
        meals: [
          for (final m in json['meals'] as List? ?? const [])
            Meal.fromJson(m as Map<String, dynamic>)
        ],
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        currency: (json['currency'] as String?) == 'omr' ? Currency.omr : Currency.jod,
        original: json['original'] as bool? ?? false,
        open: json['open'] as bool? ?? true,
      );

  /// Optional precomputed distance (unused). Provided for compatibility.
  double get distanceKm => distanceKmFrom(31.958, 35.905);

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
  final double price;
  final Currency currency;
  final double latitude, longitude;
  final bool original, open;
  final List<Meal> meals;
  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
  String area(String lang) => lang == 'ar' ? areaAr : areaEn;

  double distanceKmFrom(double fromLat, double fromLng) {
    const earthRadiusKm = 6371.0;
    double rad(double deg) => deg * math.pi / 180;
    final dLat = rad(latitude - fromLat);
    final dLng = rad(longitude - fromLng);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(fromLat)) *
            math.cos(rad(latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
