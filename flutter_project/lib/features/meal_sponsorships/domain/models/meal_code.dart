// AI-assisted change: Separates the two code purposes, adds a typeable short code to each, and records immutable history entries.
enum CodePurpose { sponsorship, redemption }

class MealCode {
  const MealCode({
    required this.id,
    required this.purpose,
    required this.restaurantId,
    required this.expiresAt,
    required this.shortCode,
    this.mealId,
    this.quantity = 1,
  });
  final String id;

  /// Six characters a person can read aloud or type when a camera is not
  /// available. Look-alike characters (0/O, 1/I) are never used.
  final String shortCode;
  final CodePurpose purpose;
  final int restaurantId, quantity;
  final String? mealId;
  final DateTime expiresAt;
  String get payload => 'ezwitti-demo:${purpose.name}:$id';
}

class MealEvent {
  const MealEvent({
    required this.purpose,
    required this.restaurantId,
    required this.quantity,
    required this.date,
    this.mealId,
  });
  final CodePurpose purpose;
  final int restaurantId, quantity;
  final DateTime date;
  final String? mealId;
}

enum FlowError {
  expired,
  used,
  invalid,
  wrongRestaurant,
  noInventory,
  noAllowance,
  mealUnavailable,
  paymentUnconfirmed,
  invalidQuantity,
  closed,
}

class FlowFailure implements Exception {
  const FlowFailure(this.error);
  final FlowError error;
}
