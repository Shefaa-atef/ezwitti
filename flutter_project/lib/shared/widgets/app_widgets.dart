// AI-assisted change: Shared ink-on-paper components: tinted logo, press feedback, status dots, account avatars, stat bands and photo cards for restaurants and dishes.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_assets.dart';
import '../../l10n/app_localizations.dart';
import '../../features/auth/domain/models/app_role.dart';
import '../../features/restaurants/data/demo_restaurant_repository.dart';
import '../../features/restaurants/domain/models/restaurant.dart';
import '../../features/meal_sponsorships/domain/models/meal_code.dart';
import '../../repository/remote/network/api_client.dart' show ApiException;

AppLocalizations l10n(BuildContext context) => AppLocalizations.of(context)!;
String language(BuildContext context) =>
    Localizations.localeOf(context).languageCode;
String number(BuildContext context, num value) =>
    NumberFormat.decimalPattern(language(context)).format(value);
String currencySymbol(BuildContext context, Currency currency) =>
    switch (currency) {
      Currency.jod => l10n(context).currencyJod,
      Currency.omr => l10n(context).currencyOmr,
    };
// English places the symbol before the amount with no gap ("JOD2.00"); a
// no-break space keeps it readable. Arabic already spaces the trailing symbol.
String money(BuildContext context, num value, Currency currency) =>
    NumberFormat.currency(
      locale: language(context),
      symbol: language(context) == 'ar'
          ? currencySymbol(context, currency)
          : '${currencySymbol(context, currency)}\u00A0',
      decimalDigits: currency.decimalDigits,
    ).format(value);

/// Sums amounts that may be in different currencies, one figure per
/// currency ("JOD 3.00 + OMR 1.500"). Zero shows in Jordanian dinars.
String moneyTotals(BuildContext context, Iterable<(num, Currency)> amounts) {
  final totals = <Currency, num>{};
  for (final (value, currency) in amounts) {
    totals[currency] = (totals[currency] ?? 0) + value;
  }
  if (totals.isEmpty) return money(context, 0, Currency.jod);
  return [
    for (final c in Currency.values)
      if (totals.containsKey(c)) money(context, totals[c]!, c),
  ].join(' + ');
}

/// Branches further than this from the reference point show only their area.
const _nearbyLimitKm = 100;

/// "Area · 2.6 km" for nearby branches, just the area for far ones (another
/// city or country), where a distance from central Amman means nothing.
String placeLine(BuildContext context, Restaurant r) {
  final km = DemoRestaurantRepository.distanceFromOrigin(r);
  final area = r.area(language(context));
  if (km >= _nearbyLimitKm) return area;
  final rounded = (km * 10).round() / 10;
  return '$area · ${number(context, rounded)} ${l10n(context).kilometers}';
}

String roleName(BuildContext context, AppRole role) => switch (role) {
  AppRole.sponsor => l10n(context).roleSponsor,
  AppRole.guest => l10n(context).roleGuest,
  AppRole.restaurant => l10n(context).roleRestaurant,
};

/// The calligraphic logo, recoloured. The source PNG is ink on a
/// transparent background, so a source-in tint repaints only the strokes.
/// This lets the same asset sit on paper or on photographs.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width = 80, this.color = AppColors.ink});
  final double width;
  final Color color;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/ezwitti-logo.png',
    width: width,
    color: color,
    colorBlendMode: BlendMode.srcIn,
    semanticLabel: l10n(context).app_name,
    fit: BoxFit.contain,
  );
}

/// A quiet grey block for grouped facts. Never nested inside another block.
class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.mist,
      borderRadius: BorderRadius.circular(AppRadii.large - 4),
    ),
    child: child,
  );
}

/// Scales its child down slightly while a finger is on it, then springs back.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = .97,
    this.haptic = true,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  var down = false;
  void _set(bool value) {
    if (widget.onTap != null && down != value) setState(() => down = value);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => _set(true),
    onTapCancel: () => _set(false),
    onTapUp: (_) => _set(false),
    onTap: widget.onTap == null
        ? null
        : () {
            if (widget.haptic) HapticFeedback.selectionClick();
            widget.onTap!();
          },
    child: AnimatedScale(
      scale: down ? widget.scale : 1,
      duration: AppMotion.of(context, AppMotion.quick),
      curve: down ? Curves.easeOut : AppMotion.settle,
      child: widget.child,
    ),
  );
}

/// [AnimatedSize] that steps aside when reduced motion is on. A zero-length
/// AnimatedSize re-dirties its own layout, so the child is returned as is.
class MotionSize extends StatelessWidget {
  const MotionSize({
    super.key,
    required this.child,
    required this.duration,
    this.curve = Curves.easeOutCubic,
  });
  final Widget child;
  final Duration duration;
  final Curve curve;
  @override
  Widget build(BuildContext context) => duration == Duration.zero
      ? child
      : AnimatedSize(duration: duration, curve: curve, child: child);
}

/// A status label on a tint of its colour, led by a small dot.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final tint = switch (color) {
      AppColors.olive => AppColors.oliveSoft,
      AppColors.clay => AppColors.claySoft,
      _ => AppColors.mist,
    };
    final fg = color == AppColors.faint ? AppColors.muted : color;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 10, 3),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(AppRadii.small + 4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: 7),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Availability wording and colour shared by list rows, map pins and cards.
(String, Color) restaurantStatus(
  BuildContext context,
  Restaurant r,
  int available,
) {
  final s = l10n(context);
  if (!r.open) return (s.closedNow, AppColors.faint);
  if (available == 0) {
    return (s.availableCount(number(context, 0)), AppColors.clay);
  }
  return (s.availableCount(number(context, available)), AppColors.olive);
}

/// Photo with a faint outline so its edge holds on white.
class FramedPhoto extends StatelessWidget {
  const FramedPhoto(
    this.asset, {
    super.key,
    required this.width,
    required this.height,
    this.radius = AppRadii.medium,
    this.dim = false,
  });
  final String asset;
  final double width, height, radius;
  final bool dim;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0x1A000000)),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Opacity(
        opacity: dim ? .45 : 1,
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

/// One restaurant as an editorial row: photo, name, place, price and stock,
/// separated from its neighbours by a hairline rather than a card.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.available,
    required this.onTap,
    this.divider = true,
  });
  final Restaurant restaurant;
  final int available;
  final VoidCallback onTap;
  final bool divider;
  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final s = l10n(context);
    final (label, color) = restaurantStatus(context, r, available);
    return Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        scale: .985,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: divider
                ? const Border(bottom: BorderSide(color: AppColors.line))
                : null,
          ),
          child: Row(
            children: [
              FramedPhoto(r.image, width: 76, height: 76, dim: !r.open),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            r.name(language(context)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (r.original) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: s.originalRestaurants,
                            child: const Icon(
                              Icons.verified_outlined,
                              size: 16,
                              color: AppColors.clay,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      placeLine(context, r),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 14,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          money(context, r.price, r.currency),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        StatusDot(label: label, color: color),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.faint, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.muted,
              textStyle: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
              ),
            ),
            child: Text(action!),
          ),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.icon = Icons.restaurant_outlined,
  });
  final String title, message;
  final Widget? action;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.oliveSoft,
            ),
            child: Icon(icon, size: 28, color: AppColors.olive),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    ),
  );
}

/// Label on the start side, value on the end side, hairline underneath.
class FactRow extends StatelessWidget {
  const FactRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasis = false,
  });
  final String label, value;
  final bool emphasis;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 13),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppColors.muted)),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasis ? 20 : 15,
            fontWeight: emphasis ? FontWeight.w800 : FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

void showFlowError(BuildContext context, FlowFailure failure) {
  final s = l10n(context);
  final message = switch (failure.error) {
    FlowError.expired => s.errorExpiredCode,
    FlowError.used => s.errorUsedCode,
    FlowError.invalid => s.errorInvalidCode,
    FlowError.wrongRestaurant => s.errorWrongRestaurant,
    FlowError.noInventory => s.errorNoInventory,
    FlowError.noAllowance => s.errorNoAllowance,
    FlowError.mealUnavailable => s.errorMealUnavailable,
    FlowError.paymentUnconfirmed => s.errorPaymentUnconfirmed,
    FlowError.invalidQuantity => s.errorQuantity,
    FlowError.closed => s.closedNow,
  };
  HapticFeedback.heavyImpact();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Shows any failure from the backend: meal rules, sign-in problems, network
/// and setup errors. Unknown failures get a general message.
void showAppError(BuildContext context, Object error) {
  if (error is FlowFailure) {
    showFlowError(context, error);
    return;
  }
  final s = l10n(context);
  final code = error is ApiException ? error.code : '';
  final message = switch (code) {
    'offline' => s.error_checkInternetTryAgain,
    'notConfigured' => s.errorNotConfigured,
    'unauthorized' => s.error_sessionExpired,
    'invalidCredentials' => s.errorInvalidCredentials,
    'emailInUse' => s.errorEmailInUse,
    'weakPassword' => s.errorWeakPassword,
    'confirmEmail' => s.errorConfirmEmail,
    'tooManyRequests' => s.errorTooManyRequests,
    'validation' => s.error_checkInputTryAgain,
    'notFound' => s.error_dataNotFound,
    'forbidden' => s.errorForbidden,
    'mealHasActivity' => s.errorMealHasActivity,
    'alreadyOnMenu' => s.errorAlreadyOnMenu,
    _ => s.common_somethingWentWrong,
  };
  HapticFeedback.heavyImpact();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Desaturates photographs of closed restaurants.
const greyscale = ColorFilter.matrix([
  .2126, .7152, .0722, 0, 0, //
  .2126, .7152, .0722, 0, 0,
  .2126, .7152, .0722, 0, 0,
  0, 0, 0, 1, 0,
]);

/// The illustrated avatar for an account type, inside a circle. The artwork
/// is scaled from the top so the loose edge at the bottom of each drawing
/// falls outside the circle.
class RoleAvatar extends StatelessWidget {
  const RoleAvatar({
    super.key,
    required this.role,
    this.size = 56,
    this.background,
    this.ring,
  });
  final AppRole role;
  final double size;

  /// Defaults to the neutral mist.
  final Color? background;
  final Color? ring;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? AppColors.mist,
      shape: BoxShape.circle,
      border: ring == null ? null : Border.all(color: ring!, width: 2),
    ),
    child: ClipOval(
      child: Transform.scale(
        scale: 1.16,
        alignment: const Alignment(0, -.55),
        child: Image.asset(
          BrandPhotos.forRole(role),
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

/// Real figures on an ink band, separated by hairlines.
class StatBand extends StatelessWidget {
  const StatBand({super.key, required this.stats, this.accent});
  final List<(String value, String label)> stats;

  /// Colour of the first figure, the one the screen is about.
  final Color? accent;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
    decoration: BoxDecoration(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(AppRadii.large),
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, (value, label)) in stats.indexed) ...[
            if (i > 0)
              const VerticalDivider(color: Color(0x2EFFFFFF), width: 1),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: i == 0 && accent != null
                              ? accent
                              : AppColors.paper,
                          fontSize: 28,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB5B5AF),
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// A tall restaurant card for horizontal carousels: photograph first, then
/// name, place and stock.
class RestaurantPhotoCard extends StatelessWidget {
  const RestaurantPhotoCard({
    super.key,
    required this.restaurant,
    required this.available,
    required this.onTap,
    this.width = 236,
    this.photoHeight = 164,
  });
  final Restaurant restaurant;
  final int available;
  final VoidCallback onTap;
  final double width, photoHeight;
  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final s = l10n(context);
    final (label, color) = restaurantStatus(context, r, available);
    Widget photo = Image.asset(
      r.image,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    if (!r.open) photo = ColorFiltered(colorFilter: greyscale, child: photo);
    return Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: photoHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.large - 4),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      photo,
                      PositionedDirectional(
                        top: 10,
                        start: 10,
                        child: _Pill(text: money(context, r.price, r.currency)),
                      ),
                      if (r.original)
                        PositionedDirectional(
                          top: 10,
                          end: 10,
                          child: Tooltip(
                            message: s.originalRestaurants,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: AppColors.clay,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.verified_outlined,
                                size: 16,
                                color: AppColors.paper,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                r.name(language(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                placeLine(context, r),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              StatusDot(label: label, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dish card: photograph, dish name, and the restaurant serving it.
class MealPhotoCard extends StatelessWidget {
  const MealPhotoCard({
    super.key,
    required this.meal,
    required this.restaurant,
    required this.onTap,
    this.width = 164,
  });
  final Meal meal;
  final Restaurant restaurant;
  final VoidCallback onTap;
  final double width;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Pressable(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: FramedPhoto(
                meal.image,
                width: width,
                height: width,
                radius: AppRadii.large - 4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              meal.name(language(context)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                height: 1.3,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              restaurant.name(language(context)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(AppRadii.small + 4),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    ),
  );
}

/// A horizontally scrolling row that bleeds to the screen edges while its
/// first item lines up with the page margin.
class EdgeCarousel extends StatelessWidget {
  const EdgeCarousel({
    super.key,
    required this.height,
    required this.children,
    this.margin = 20,
    this.gap = 14,
  });
  final double height, margin, gap;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: margin),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(width: gap),
      itemBuilder: (_, i) => children[i],
    ),
  );
}

IconData roleIcon(AppRole role) => switch (role) {
  AppRole.sponsor => Icons.favorite_outline,
  AppRole.guest => Icons.restaurant_outlined,
  AppRole.restaurant => Icons.storefront_outlined,
};

/// [RoleAvatar] with a small badge in the account type's colour, the one
/// place the role hue appears at rest.
class RoleBadgeAvatar extends StatelessWidget {
  const RoleBadgeAvatar({
    super.key,
    required this.role,
    this.size = 56,
    this.background,
  });
  final AppRole role;
  final double size;
  final Color? background;
  @override
  Widget build(BuildContext context) {
    final badge = (size * .3).clamp(16.0, 30.0);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          RoleAvatar(role: role, size: size, background: background),
          PositionedDirectional(
            bottom: -1,
            end: -1,
            child: Container(
              width: badge,
              height: badge,
              decoration: BoxDecoration(
                color: RolePalette.of(role).accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.paper, width: 2),
              ),
              child: Icon(
                roleIcon(role),
                size: badge * .52,
                color: AppColors.paper,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
