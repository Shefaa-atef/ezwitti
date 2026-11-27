// AI-assisted change: Keeps restaurant and menu data independent of Flutter widgets, including plain coordinates for the map.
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
}
