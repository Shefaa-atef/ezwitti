// AI-assisted change: Menus and editable meals as the restaurant-management API returns them (numeric ids, snake_case fields), kept apart from the guest-facing Meal model.
import '../../../restaurants/domain/models/restaurant.dart'
    show assetForImageKey;

/// A meal the restaurant can edit. Unlike the guest-facing `Meal`, it carries
/// the database id that the management endpoints need.
class ManagedMeal {
  const ManagedMeal({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr = '',
    this.descriptionEn = '',
    required this.imageKey,
    this.available = true,
  });

  final int id;
  final String slug, nameAr, nameEn, descriptionAr, descriptionEn;

  /// File name under assets/images/, as stored by the API (`falafel.png`).
  final String imageKey;
  final bool available;

  String name(String language) => language == 'ar' ? nameAr : nameEn;
  String description(String language) =>
      language == 'ar' ? descriptionAr : descriptionEn;
  String get imageAsset => assetForImageKey(imageKey);

  factory ManagedMeal.fromJson(Map<String, dynamic> json) => ManagedMeal(
    id: (json['id'] as num).toInt(),
    slug: json['slug'] as String? ?? '',
    nameAr: json['name_ar'] as String? ?? '',
    nameEn: json['name_en'] as String? ?? '',
    descriptionAr: json['description_ar'] as String? ?? '',
    descriptionEn: json['description_en'] as String? ?? '',
    imageKey: json['image'] as String? ?? '',
    available: json['available'] as bool? ?? true,
  );

  ManagedMeal copyWith({
    String? slug,
    String? nameAr,
    String? nameEn,
    String? descriptionAr,
    String? descriptionEn,
    String? imageKey,
    bool? available,
  }) => ManagedMeal(
    id: id,
    slug: slug ?? this.slug,
    nameAr: nameAr ?? this.nameAr,
    nameEn: nameEn ?? this.nameEn,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    descriptionEn: descriptionEn ?? this.descriptionEn,
    imageKey: imageKey ?? this.imageKey,
    available: available ?? this.available,
  );
}

/// The fields a restaurant fills in to create or edit a meal.
class MealDraft {
  const MealDraft({
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.imageKey,
    required this.available,
  });

  final String slug, nameAr, nameEn, descriptionAr, descriptionEn, imageKey;
  final bool available;

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name_ar': nameAr,
    'name_en': nameEn,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'image': imageKey,
    'available': available,
  };
}

/// One of a restaurant's menus. [meals] is filled only by the detail call.
class RestaurantMenu {
  const RestaurantMenu({
    required this.id,
    required this.restaurantId,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr = '',
    this.descriptionEn = '',
    this.isActive = true,
    this.meals = const [],
  });

  final int id, restaurantId;
  final String nameAr, nameEn, descriptionAr, descriptionEn;
  final bool isActive;
  final List<ManagedMeal> meals;

  String name(String language) => language == 'ar' ? nameAr : nameEn;
  String description(String language) =>
      language == 'ar' ? descriptionAr : descriptionEn;

  factory RestaurantMenu.fromJson(Map<String, dynamic> json) => RestaurantMenu(
    id: (json['id'] as num).toInt(),
    restaurantId: (json['restaurant_id'] as num).toInt(),
    nameAr: json['name_ar'] as String? ?? '',
    nameEn: json['name_en'] as String? ?? '',
    descriptionAr: json['description_ar'] as String? ?? '',
    descriptionEn: json['description_en'] as String? ?? '',
    isActive: json['is_active'] as bool? ?? true,
    meals: [
      for (final meal in json['meals'] as List? ?? const [])
        ManagedMeal.fromJson(meal as Map<String, dynamic>),
    ],
  );

  RestaurantMenu copyWith({
    String? nameAr,
    String? nameEn,
    String? descriptionAr,
    String? descriptionEn,
    bool? isActive,
    List<ManagedMeal>? meals,
  }) => RestaurantMenu(
    id: id,
    restaurantId: restaurantId,
    nameAr: nameAr ?? this.nameAr,
    nameEn: nameEn ?? this.nameEn,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    descriptionEn: descriptionEn ?? this.descriptionEn,
    isActive: isActive ?? this.isActive,
    meals: meals ?? this.meals,
  );
}

/// The fields a restaurant fills in to create or edit a menu.
class MenuDraft {
  const MenuDraft({
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.isActive,
  });

  final String nameAr, nameEn, descriptionAr, descriptionEn;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'name_ar': nameAr,
    'name_en': nameEn,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'is_active': isActive,
  };
}
