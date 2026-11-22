// AI-assisted change: Shares the small native design components and localized display helpers used by each role.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../features/auth/domain/models/app_role.dart';
import '../../features/restaurants/domain/models/restaurant.dart';
import '../../features/meal_sponsorships/domain/models/meal_code.dart';

AppLocalizations l10n(BuildContext context) => AppLocalizations.of(context)!;
String language(BuildContext context) =>
    Localizations.localeOf(context).languageCode;
String number(BuildContext context, num value) =>
    NumberFormat.decimalPattern(language(context)).format(value);
String money(BuildContext context, num value) => NumberFormat.currency(
  locale: language(context),
  symbol: l10n(context).currencyJod,
  decimalDigits: 2,
).format(value);
String roleName(BuildContext context, AppRole role) => switch (role) {
  AppRole.sponsor => l10n(context).roleSponsor,
  AppRole.guest => l10n(context).roleGuest,
  AppRole.restaurant => l10n(context).roleRestaurant,
};

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width = 80});
  final double width;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/ezwitti-logo.png',
    width: width,
    semanticLabel: l10n(context).app_name,
    fit: BoxFit.contain,
  );
}

class DemoNote extends StatelessWidget {
  const DemoNote({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      '${l10n(context).demoLabel} · ${l10n(context).demoDisclaimer}',
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12, color: AppColors.muted),
    ),
  );
}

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
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: child,
  );
}

class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.available,
    required this.onTap,
  });
  final Restaurant restaurant;
  final int available;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final s = l10n(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    r.image,
                    width: 78,
                    height: 84,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.name(language(context)),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${r.area(language(context))} · ${number(context, r.distanceKm)} ${s.kilometers}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        children: [
                          Text(
                            money(context, r.price),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            !r.open
                                ? s.closedNow
                                : s.availableCount(number(context, available)),
                            style: const TextStyle(
                              color: AppColors.green,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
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
  });
  final String title, message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.restaurant_outlined, size: 40, color: AppColors.green),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        if (action != null) ...[const SizedBox(height: 24), action!],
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
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
