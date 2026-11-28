// AI-assisted change: Code purposes, typeable short codes whose QR payload matches the API, JSON readers for API codes and history, and the shared flow errors.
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

  /// What the QR image encodes. The API accepts this or the typed short code.
  String get payload => 'ezwitti:$shortCode';

  /// Reads a code from the API (`toCodeResponse` in the backend).
  factory MealCode.fromJson(Map<String, dynamic> json) => MealCode(
    id: json['id'] as String,
    purpose: CodePurpose.values.byName(json['purpose'] as String),
    restaurantId: (json['restaurantId'] as num).toInt(),
    expiresAt: DateTime.parse(json['expiresAt'] as String).toLocal(),
    shortCode: json['shortCode'] as String,
    mealId: json['mealId'] as String?,
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  );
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

  /// Reads a history entry from the API (`toEventResponse` in the backend).
  factory MealEvent.fromJson(Map<String, dynamic> json) => MealEvent(
    purpose: CodePurpose.values.byName(json['purpose'] as String),
    restaurantId: (json['restaurantId'] as num).toInt(),
    quantity: (json['quantity'] as num).toInt(),
    date: DateTime.parse(json['date'] as String).toLocal(),
    mealId: json['mealId'] as String?,
  );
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
