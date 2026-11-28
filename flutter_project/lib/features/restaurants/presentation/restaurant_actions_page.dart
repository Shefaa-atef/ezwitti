// AI-assisted change: Keeps restaurant payment confirmation separate from guest-code scanning, with the shared rolling stepper, a drawn scanner viewfinder, and typed code entry as an alternative to scanning.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/presentation/sponsorship_page.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../meal_redemptions/presentation/code_entry.dart';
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
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const SizedBox(height: 16),
          Text(
            s.quantityLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 16),
          ),
          QuantityStepper(
            value: quantity,
            onChanged: (value) => setState(() => quantity = value),
          ),
          const SizedBox(height: 24),
          FactRow(
            label: s.totalLabel,
            value: money(context, r.price * quantity, r.currency),
            emphasis: true,
          ),
          const SizedBox(height: 20),
          Surface(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: CheckboxListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              controlAffinity: ListTileControlAffinity.leading,
              value: paid,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() => paid = value ?? false);
              },
              title: Text(s.paymentReceived),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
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
                    HapticFeedback.mediumImpact();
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
    void showReceipt(MealEvent event) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealReceiptPage(event: event)),
    );
    final content = ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const ScanViewfinder(),
        const SizedBox(height: 22),
        Text(
          s.restaurantScanHint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: code == null
              ? null
              : () {
                  try {
                    showReceipt(
                      ref
                          .read(mealFlowProvider.notifier)
                          .redeemGuest(code.id, 1),
                    );
                  } on FlowFailure catch (error) {
                    showFlowError(context, error);
                  }
                },
          label: Text(s.simulateGuestScan),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  s.orLabel,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        // Staff type the six characters printed under the guest's QR.
        ManualCodeEntry(
          onSubmit: (entered) {
            try {
              showReceipt(
                ref
                    .read(mealFlowProvider.notifier)
                    .redeemGuestByShortCode(entered, 1),
              );
              return true;
            } on FlowFailure catch (error) {
              showFlowError(context, error);
              return false;
            }
          },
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
