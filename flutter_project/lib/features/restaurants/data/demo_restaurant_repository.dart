// AI-assisted change: On-device restaurant data used when the app runs without the backend, with approximate neighbourhood coordinates in Amman.
import '../domain/models/restaurant.dart';
import 'restaurant_repository.dart';

class DemoRestaurantRepository extends RestaurantRepository {
  DemoRestaurantRepository({
    this.initialInventory = const {1: 18, 2: 7, 3: 12, 4: 0},
    this.initialAllowance = 2,
  });
  @override
  final Map<int, int> initialInventory;
  @override
  final int initialAllowance;
  static const chicken = Meal(
    id: 'chicken',
    nameAr: 'دجاج مشوي مع الأرز',
    nameEn: 'Chicken and rice',
    descriptionAr: 'دجاج مشوي، أرز، سلطة وخبز',
    descriptionEn: 'Grilled chicken, rice, salad and bread',
    image: 'assets/images/chicken-rice.png',
  );
  static const mansaf = Meal(
    id: 'mansaf',
    nameAr: 'منسف بلدي',
    nameEn: 'Traditional mansaf',
    descriptionAr: 'لحم، أرز، جميد وخبز شراك',
    descriptionEn: 'Lamb, rice, jameed and flatbread',
    image: 'assets/images/jordanian-table.png',
  );
  static const falafel = Meal(
    id: 'falafel',
    nameAr: 'وجبة فلافل متكاملة',
    nameEn: 'Falafel meal',
    descriptionAr: 'فلافل، حمص، سلطة وخبز',
    descriptionEn: 'Falafel, hummus, salad and bread',
    image: 'assets/images/falafel.png',
  );
  static const unavailable = Meal(
    id: 'falafel-off',
    nameAr: 'فلافل متكاملة',
    nameEn: 'Falafel platter',
    descriptionAr: 'فلافل، حمص، سلطة وخبز',
    descriptionEn: 'Falafel, hummus, salad and bread',
    image: 'assets/images/falafel.png',
    available: false,
  );
  @override
  final List<Restaurant> restaurants = const [
    Restaurant(
      id: 1,
      nameAr: 'دار عزوتي',
      nameEn: 'Dar Ezwitti',
      areaAr: 'جبل اللويبدة',
      areaEn: 'Jabal Al Lweibdeh',
      price: 2,
      image: 'assets/images/storefront.png',
      distanceKm: .8,
      latitude: 31.9590,
      longitude: 35.9262,
      meals: [mansaf, chicken, unavailable],
      original: true,
    ),
    Restaurant(
      id: 2,
      nameAr: 'مذاق البلد',
      nameEn: 'Mazaq Al Balad',
      areaAr: 'الشميساني',
      areaEn: 'Shmeisani',
      price: 2.5,
      image: 'assets/images/chicken-rice.png',
      distanceKm: 2.4,
      latitude: 31.9733,
      longitude: 35.903,
      meals: [chicken, mansaf],
    ),
    Restaurant(
      id: 3,
      nameAr: 'فلافل الدوار',
      nameEn: 'Falafel Al Dawwar',
      areaAr: 'جبل عمّان',
      areaEn: 'Jabal Amman',
      price: 1.5,
      image: 'assets/images/falafel.png',
      distanceKm: 1.6,
      latitude: 31.9500,
      longitude: 35.9190,
      meals: [falafel],
    ),
    Restaurant(
      id: 4,
      nameAr: 'سفرة عمّان',
      nameEn: 'Sofret Amman',
      areaAr: 'الصويفية',
      areaEn: 'Sweifieh',
      price: 3,
      image: 'assets/images/jordanian-table.png',
      distanceKm: 4.1,
      latitude: 31.9566,
      longitude: 35.8641,
      meals: [mansaf, chicken],
      original: true,
      open: false,
    ),
  ];
}
