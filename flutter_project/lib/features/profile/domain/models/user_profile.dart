// AI-assisted change: Plain profile model for personal details, restaurant assignment, notification choices, and privacy choices.

/// What a person has told the app about themselves and how they want to be
/// treated. Privacy choices default to the most private option.
class UserProfile {
  const UserProfile({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.restaurantId,
    this.notifyCodes = true,
    this.notifyActivity = true,
    this.notifyNearby = false,
    this.giveAnonymously = true,
    this.shareFirstName = false,
  });

  final String name, phone, email;
  final int? restaurantId;
  final bool notifyCodes, notifyActivity, notifyNearby;

  /// Sponsors: restaurants and guests never see the sponsor's name.
  final bool giveAnonymously;

  /// Guests: the restaurant sees only the first name, and only at pickup.
  final bool shareFirstName;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    int? restaurantId,
    bool? notifyCodes,
    bool? notifyActivity,
    bool? notifyNearby,
    bool? giveAnonymously,
    bool? shareFirstName,
  }) => UserProfile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    restaurantId: restaurantId ?? this.restaurantId,
    notifyCodes: notifyCodes ?? this.notifyCodes,
    notifyActivity: notifyActivity ?? this.notifyActivity,
    notifyNearby: notifyNearby ?? this.notifyNearby,
    giveAnonymously: giveAnonymously ?? this.giveAnonymously,
    shareFirstName: shareFirstName ?? this.shareFirstName,
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
    if (restaurantId != null) 'restaurantId': restaurantId,
    'notifyCodes': notifyCodes,
    'notifyActivity': notifyActivity,
    'notifyNearby': notifyNearby,
    'giveAnonymously': giveAnonymously,
    'shareFirstName': shareFirstName,
  };

  factory UserProfile.fromJson(Map<String, Object?> json) {
    const defaults = UserProfile();
    String text(String key, String fallback) =>
        json[key] is String ? json[key]! as String : fallback;
    bool flag(String key, bool fallback) =>
        json[key] is bool ? json[key]! as bool : fallback;
    return UserProfile(
      name: text('name', defaults.name),
      phone: text('phone', defaults.phone),
      email: text('email', defaults.email),
      restaurantId: json['restaurantId'] is num
          ? (json['restaurantId']! as num).toInt()
          : null,
      notifyCodes: flag('notifyCodes', defaults.notifyCodes),
      notifyActivity: flag('notifyActivity', defaults.notifyActivity),
      notifyNearby: flag('notifyNearby', defaults.notifyNearby),
      giveAnonymously: flag('giveAnonymously', defaults.giveAnonymously),
      shareFirstName: flag('shareFirstName', defaults.shareFirstName),
    );
  }
}
