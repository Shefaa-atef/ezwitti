// AI-assisted change: Restaurant payment confirmation and guest-code serving through the backend (on-device or live), with the rolling stepper, a drawn viewfinder, and typed code entry; demo scan buttons exist only on-device.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/backend/app_backend.dart';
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
  var _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    try {
      final code = await ref
          .read(appBackendProvider)
          .confirmSponsorship(1, quantity);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MealCodePage(code: code)),
      );
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
          onPressed: paid && !_busy ? _confirm : null,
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
    final backend = ref.watch(appBackendProvider);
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
        // TODO(camera): live mode reads guest codes by typing until camera
        // scanning is added; the demo button only exists on-device, where
        // the guest's code is on the same phone.
        if (!backend.live) ...[
          const SizedBox(height: 22),
          FilledButton.icon(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: code == null
                ? null
                : () async {
                    try {
                      showReceipt(
                        await backend.redeemGuestCode(code.shortCode, 1),
                      );
                    } catch (error) {
                      if (context.mounted) showAppError(context, error);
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
        ] else
          const SizedBox(height: 26),
        // Staff type the six characters printed under the guest's QR.
        ManualCodeEntry(
          onSubmit: (entered) async {
            try {
              final event = await backend.redeemGuestCode(entered, 1);
              if (context.mounted) showReceipt(event);
              return true;
            } catch (error) {
              if (context.mounted) showAppError(context, error);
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
