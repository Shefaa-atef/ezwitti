// AI-assisted change: Names every onboarding illustration, its tints and every account avatar in one place, and keeps each account type's hue for small details and motion.
import 'package:flutter/painting.dart';

import '../../features/auth/domain/models/app_role.dart';
import 'app_theme.dart';

/// Illustration slots. The files are line drawings on transparent
/// backgrounds, so they must sit on a light surface. To replace one, add the
/// file under `assets/images/` (already declared in pubspec.yaml) and change
/// its path here.
abstract final class BrandPhotos {
  /// One illustration per onboarding step, in order: the platform, the
  /// sponsor, the guest and the restaurant.
  static const onboarding = [
    'assets/images/onboarding-platform.png',
    'assets/images/onboarding-sponsor.png',
    'assets/images/onboarding-guest.png',
    'assets/images/onboarding-restaurant.png',
  ];

  /// Soft disc colour behind each onboarding illustration, in the same order.
  static const onboardingTints = [
    AppColors.sand,
    AppColors.claySoft,
    AppColors.oliveSoft,
    AppColors.sageSoft,
  ];

  /// Progress-bar colour for each onboarding step, shown on the black panel.
  static const onboardingAccents = [
    AppColors.paper,
    AppColors.clayLight,
    AppColors.oliveLight,
    AppColors.sage,
  ];

  /// Account avatars used by the role picker, the homes and the profile.
  static const sponsor = 'assets/images/azem.png';
  static const guest = 'assets/images/mazom.png';
  static const restaurant = 'assets/images/resturant avatar.png';

  static String forRole(AppRole role) => switch (role) {
    AppRole.sponsor => sponsor,
    AppRole.guest => guest,
    AppRole.restaurant => restaurant,
  };
}

/// The hue of an account type. Used only in small details and in motion:
/// the role badge on avatars, the profile header tint, the role pill, and
/// the colour a role card fills with while pressed. Large surfaces stay
/// black and white.
class RolePalette {
  const RolePalette._(this.accent, this.soft, this.onInk);

  /// Strong tone for badges and fills behind white text.
  final Color accent;

  /// Tint for the profile header.
  final Color soft;

  /// Light tone for highlights on ink.
  final Color onInk;

  static const sponsor = RolePalette._(
    AppColors.clay,
    AppColors.claySoft,
    AppColors.clayLight,
  );
  static const guest = RolePalette._(
    AppColors.olive,
    AppColors.oliveSoft,
    AppColors.oliveLight,
  );
  static const restaurant = RolePalette._(
    AppColors.sageDeep,
    AppColors.sageSoft,
    AppColors.sage,
  );

  static RolePalette of(AppRole role) => switch (role) {
    AppRole.sponsor => sponsor,
    AppRole.guest => guest,
    AppRole.restaurant => restaurant,
  };
}
