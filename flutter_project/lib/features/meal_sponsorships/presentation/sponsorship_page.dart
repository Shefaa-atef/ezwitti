// AI-assisted change: Quantity selection as a large rolling counter with repeat-on-hold steppers, the external-payment steps, and the sponsor scanner that reads or accepts the restaurant's confirmation code; the sponsor never shows a code.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/backend/app_backend.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../providers/meal_flow_providers.dart';
import '../domain/models/meal_code.dart';
import '../../meal_redemptions/presentation/code_entry.dart';
import '../../meal_redemptions/presentation/meal_code_page.dart';

class SponsorshipPage extends ConsumerStatefulWidget {
  const SponsorshipPage({super.key, required this.restaurantId});
  final int restaurantId;
  @override
  ConsumerState<SponsorshipPage> createState() => _SponsorshipPageState();
}

class _SponsorshipPageState extends ConsumerState<SponsorshipPage> {
  var quantity = 5;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(widget.restaurantId);
    return Scaffold(
      appBar: AppBar(title: Text(r.name(language(context)))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const SizedBox(height: 28),
          Text(
            s.quantityLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 16),
          ),
          const SizedBox(height: 8),
          QuantityStepper(
            value: quantity,
            onChanged: (value) => setState(() => quantity = value),
          ),
          const SizedBox(height: 36),
          FactRow(label: s.mealPrice, value: money(context, r.price, r.currency)),
          FactRow(
            label: s.totalLabel,
            value: money(context, r.price * quantity, r.currency),
            emphasis: true,
          ),
          const SizedBox(height: 16),
          Text(s.fixedPriceHint, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ExternalPaymentPage(restaurantId: r.id, quantity: quantity),
            ),
          ),
          child: Text(s.continueLabel),
        ),
      ),
    );
  }
}

/// A large counter between two round steppers. Digits roll up or down in
/// the direction of the change; holding a stepper repeats it.
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 50,
  });
  final int value, min, max;
  final ValueChanged<int> onChanged;
  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  var _up = true;
  Timer? _repeat;

  void _step(int delta) {
    final next = widget.value + delta;
    if (next < widget.min || next > widget.max) {
      _repeat?.cancel();
      return;
    }
    HapticFeedback.selectionClick();
    _up = delta > 0;
    widget.onChanged(next);
  }

  void _hold(int delta) {
    _repeat?.cancel();
    _repeat = Timer.periodic(
      const Duration(milliseconds: 110),
      (_) => _step(delta),
    );
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    Widget button(int delta, IconData icon, String tooltip) {
      final enabled = delta > 0
          ? widget.value < widget.max
          : widget.value > widget.min;
      return GestureDetector(
        onLongPressStart: enabled ? (_) => _hold(delta) : null,
        onLongPressEnd: (_) => _repeat?.cancel(),
        child: IconButton.outlined(
          tooltip: tooltip,
          onPressed: enabled ? () => _step(delta) : null,
          style: IconButton.styleFrom(
            minimumSize: const Size(56, 56),
            side: BorderSide(
              color: enabled ? AppColors.ink : AppColors.line,
              width: 1.2,
            ),
          ),
          icon: Icon(icon),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        button(1, Icons.add, s.increaseLabel),
        SizedBox(
          width: 150,
          height: 96,
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 220),
              ),
              transitionBuilder: (child, animation) {
                final incoming = child.key == ValueKey(widget.value);
                final from = (_up ? 1 : -1) * (incoming ? .6 : -.6);
                return SlideTransition(
                  position: Tween(begin: Offset(0, from), end: Offset.zero)
                      .animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: Center(
                key: ValueKey(widget.value),
                child: Text(
                  number(context, widget.value),
                  style: const TextStyle(
                    fontSize: 72,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
        button(-1, Icons.remove, s.decreaseLabel),
      ],
    );
  }
}

/// The sponsor pays at the restaurant. Confirming the payment is the
/// restaurant's job, so this page only explains the steps and leads to the
/// scanner for the restaurant's confirmation code.
class ExternalPaymentPage extends ConsumerWidget {
  const ExternalPaymentPage({
    super.key,
    required this.restaurantId,
    required this.quantity,
  });
  final int restaurantId, quantity;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(restaurantId);
    final steps = [s.payStep1, s.payStep2, s.payStep3];
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            s.payRestaurant,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            s.paymentInstructions,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          FactRow(label: s.roleRestaurant, value: r.name(language(context))),
          FactRow(label: s.quantityLabel, value: number(context, quantity)),
          FactRow(
            label: s.totalLabel,
            value: money(context, quantity * r.price, r.currency),
            emphasis: true,
          ),
          const SizedBox(height: 26),
          for (final (i, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == steps.length - 1
                          ? AppColors.ink
                          : AppColors.mist,
                    ),
                    child: Text(
                      number(context, i + 1),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: i == steps.length - 1
                            ? AppColors.paper
                            : AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(step, style: const TextStyle(height: 1.45)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton.icon(
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  SponsorScanPage(restaurantId: r.id, quantity: quantity),
            ),
          ),
          label: Text(s.scanSponsorCode),
        ),
      ),
    );
  }
}

/// The sponsor scans, or types, the code the restaurant shows after it
/// confirms the payment. The sponsor never shows a code of their own.
class SponsorScanPage extends ConsumerWidget {
  const SponsorScanPage({
    super.key,
    required this.restaurantId,
    required this.quantity,
  });
  final int restaurantId, quantity;

  void _record(BuildContext context, MealEvent event) {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealReceiptPage(event: event)),
    );
  }

  /// On-device demo only: stands in for the camera by reading the
  /// restaurant's active confirmation, or creating the one its QR would carry.
  void _demoScan(BuildContext context, WidgetRef ref) {
    final vm = ref.read(mealFlowProvider.notifier);
    try {
      final shown = ref.read(mealFlowProvider).sponsorCode;
      final code =
          shown != null &&
              shown.restaurantId == restaurantId &&
              vm.secondsLeft(shown) > 0
          ? shown
          : vm.activateSponsorship(
              restaurantId,
              quantity,
              paymentReceived: true,
            );
      _record(context, vm.completeSponsorship(code.id, restaurantId));
    } on FlowFailure catch (error) {
      showFlowError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final backend = ref.watch(appBackendProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.scanSponsorCode)),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const ScanViewfinder(),
          const SizedBox(height: 18),
          Text(
            s.sponsorScanHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          // TODO(camera): live mode reads the code by typing until camera
          // scanning is added; the demo button only exists on-device.
          if (!backend.live) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: () => _demoScan(context, ref),
              label: Text(s.scanSponsorCode),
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
          ManualCodeEntry(
            onSubmit: (entered) async {
              try {
                final event = await backend.completeSponsorship(
                  entered,
                  restaurantId,
                );
                if (context.mounted) _record(context, event);
                return true;
              } catch (error) {
                if (context.mounted) showAppError(context, error);
                return false;
              }
            },
          ),
        ],
      ),
    );
  }
}
