// AI-assisted change: Keeps restaurant payment confirmation separate from guest-code scanning in the native demo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../meal_redemptions/presentation/meal_code_page.dart';

class RestaurantConfirmPage extends ConsumerStatefulWidget {
  const RestaurantConfirmPage({super.key});
  @override
  ConsumerState<RestaurantConfirmPage> createState() =>
      _RestaurantConfirmPageState();
}

class _RestaurantConfirmPageState extends ConsumerState<RestaurantConfirmPage> {
  var quantity = 5;
  var paid = false;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(1);
    return Scaffold(
      appBar: AppBar(title: Text(s.confirmSponsorship)),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const DemoNote(),
          Text(s.quantityLabel, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: s.increaseLabel,
                onPressed: quantity < 50
                    ? () => setState(() => quantity++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  number(context, quantity),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              IconButton(
                tooltip: s.decreaseLabel,
                onPressed: quantity > 1
                    ? () => setState(() => quantity--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Surface(
            child: Column(
              children: [
                Text(s.totalLabel),
                Text(
                  money(context, r.price * quantity),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: paid,
            onChanged: (value) => setState(() => paid = value ?? false),
            title: Text(s.paymentReceived),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: paid
              ? () {
                  try {
                    final code = ref
                        .read(mealFlowProvider.notifier)
                        .activateSponsorship(
                          1,
                          quantity,
                          paymentReceived: paid,
                        );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealCodePage(code: code),
                      ),
                    );
                  } on FlowFailure catch (error) {
                    showFlowError(context, error);
                  }
                }
              : null,
          child: Text(s.activateSponsorCode),
        ),
      ),
    );
  }
}

class GuestScanPage extends ConsumerWidget {
  const GuestScanPage({super.key, this.embedded = false});
  final bool embedded;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final code = ref.watch(mealFlowProvider).guestCode;
    final content = ListView(
      padding: const EdgeInsets.all(22),
      children: [
        if (!embedded) const DemoNote(),
        Container(
          height: 210,
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.qr_code_scanner,
            color: Colors.white,
            size: 100,
          ),
        ),
        const SizedBox(height: 24),
        Text(s.restaurantScanHint, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: code == null
              ? null
              : () {
                  try {
                    final event = ref
                        .read(mealFlowProvider.notifier)
                        .redeemGuest(code.id, 1);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealReceiptPage(event: event),
                      ),
                    );
                  } on FlowFailure catch (error) {
                    showFlowError(context, error);
                  }
                },
          child: Text(s.simulateGuestScan),
        ),
      ],
    );
    return embedded
        ? content
        : Scaffold(
            appBar: AppBar(title: Text(s.scanGuestCode)),
            body: content,
          );
  }
}
