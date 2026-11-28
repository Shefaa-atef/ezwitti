// AI-assisted change: Supplies the real Ezwitti branches (Downtown Amman and Samail, Oman) with their published menus, each priced in its own currency, while the real API remains unconnected.
// Sources (checked November 2026):
// - Downtown Amman: ezwitti.org/about (branch, founded 2015, about 250 guests a day), HappyCow and thisisamman.com (King Hussein Street, traditional breakfast dishes).
// - Samail: ezwitti.org/contact and ezwitti.org/menu (Al Madrah Street, Samail, Ad Dakhiliyah; hours; menu items).
// Approximate or not yet live:
// - Coordinates are approximate street positions; no source gives exact ones.
// - Sponsored-meal prices were set by the product owner.
// - initialInventory is sample stock until a backend provides live counts.
// - Photographs are the app's illustrative food images, not branch photos.

import '../domain/models/restaurant.dart';
import 'restaurant_repository.dart';

class DemoRestaurantRepository extends RestaurantRepository {
  DemoRestaurantRepository({
    this.initialInventory = const {1: 18, 2: 7},
    this.initialAllowance = 2,
    this.restaurants = branches,
  });
  @override
  final Map<int, int> initialInventory;
  @override
  final int initialAllowance;
  final List<Restaurant> restaurants;

  /// The point distances are measured from. The app has no user location, so
  /// this is central Amman (where the map used to open).
  static const originLatitude = 31.958, originLongitude = 35.905;

  static double distanceFromOrigin(Restaurant r) =>
      r.distanceKmFrom(originLatitude, originLongitude);

  // Downtown Amman: traditional Jordanian breakfast dishes.
  static const qalayetBandora = Meal(
    id: 'qalayet-bandora',
    nameAr: 'قلاية بندورة',
    nameEn: 'Tomato qalayet',
    descriptionAr: 'بندورة مطبوخة بزيت الزيتون مع الخبز',
    descriptionEn: 'Tomatoes cooked in olive oil, with bread',
    image: 'assets/images/food-tomato-qalayet.png',
  );
  static const foul = Meal(
    id: 'foul',
    nameAr: 'فول مدمس',
    nameEn: 'Foul medames',
    descriptionAr: 'فول بزيت الزيتون مع الخبز',
    descriptionEn: 'Fava beans with olive oil and bread',
    image: 'assets/images/food-foul-medames.png',
  );
  static const hummus = Meal(
    id: 'hummus',
    nameAr: 'حمص',
    nameEn: 'Hummus',
    descriptionAr: 'حمص بالطحينة وزيت الزيتون مع الخبز',
    descriptionEn: 'Hummus with tahini, olive oil and bread',
    image: 'assets/images/food-hummus.png',
  );
  static const falafel = Meal(
    id: 'falafel',
    nameAr: 'فلافل',
    nameEn: 'Falafel',
    descriptionAr: 'فلافل مع الخبز والخضار',
    descriptionEn: 'Falafel with bread and vegetables',
    image: 'assets/images/falafel.png',
  );
  static const mufarakeh = Meal(
    id: 'mufarakeh',
    nameAr: 'مفكرة بطاطا',
    nameEn: 'Potato mufarakeh',
    descriptionAr: 'بطاطا مكعبات مطبوخة مع البيض',
    descriptionEn: 'Diced potatoes cooked with eggs',
    image: 'assets/images/food-potato-mufarakeh.png',
  );

  // Samail: items from the branch's published menu.
  static const chickenSandwich = Meal(
    id: 'chicken-sandwich',
    nameAr: 'سندويش دجاج',
    nameEn: 'Chicken sandwich',
    descriptionAr: 'من قائمة السندويشات',
    descriptionEn: 'From the sandwich menu',
    image: 'assets/images/food-chicken-sandwich.png',
  );
  static const falafelSandwich = Meal(
    id: 'falafel-sandwich',
    nameAr: 'سندويش فلافل',
    nameEn: 'Falafel sandwich',
    descriptionAr: 'من قائمة السندويشات',
    descriptionEn: 'From the sandwich menu',
    image: 'assets/images/food-falafel-sandwich.png',
  );
  static const eggSandwich = Meal(
    id: 'egg-sandwich',
    nameAr: 'سندويش بيض',
    nameEn: 'Egg sandwich',
    descriptionAr: 'من قائمة السندويشات',
    descriptionEn: 'From the sandwich menu',
    image: 'assets/images/food-egg-sandwich.png',
  );
  static const shawarmaMutabbaq = Meal(
    id: 'shawarma-mutabbaq',
    nameAr: 'مطبق شاورما',
    nameEn: 'Shawarma mutabbaq',
    descriptionAr: 'من قائمة السندويشات',
    descriptionEn: 'From the sandwich menu',
    image: 'assets/images/food-shawarma-mutabbaq.png',
  );
  static const luqaimat = Meal(
    id: 'luqaimat',
    nameAr: 'لقيمات',
    nameEn: 'Luqaimat',
    descriptionAr: 'من قائمة الحلويات',
    descriptionEn: 'From the sweets menu',
    image: 'assets/images/food-luqaimat.png',
  );

  static const branches = [
    Restaurant(
      id: 1,
      nameAr: 'عزوتي وسط البلد',
      nameEn: 'Ezwitti Downtown',
      areaAr: 'شارع الملك حسين، وسط البلد، عمّان',
      areaEn: 'King Hussein Street, Downtown Amman',
      price: 1,
      currency: Currency.jod,
      image: 'assets/images/storefront.png',
      latitude: 31.9532,
      longitude: 35.9318,
      meals: [qalayetBandora, foul, hummus, falafel, mufarakeh],
      original: true,
    ),
    Restaurant(
      id: 2,
      nameAr: 'عزوتي سمائل',
      nameEn: 'Ezwitti Samail',
      areaAr: 'شارع المدرة، سمائل، عُمان',
      areaEn: 'Al Madrah Street, Samail, Oman',
      price: 1.5,
      currency: Currency.omr,
      image: 'assets/images/food-chicken-sandwich.png',
      latitude: 23.3030,
      longitude: 57.9780,
      meals: [
        chickenSandwich,
        falafelSandwich,
        eggSandwich,
        shawarmaMutabbaq,
        luqaimat,
      ],
      original: true,
    ),
  ];

  Restaurant find(int id) => restaurants.firstWhere((r) => r.id == id);
}
