// AI-assisted change: Implements native quantity selection and transparent external-payment demonstration, without a payment gateway.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../providers/meal_flow_providers.dart';
import '../domain/models/meal_code.dart';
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
        padding: const EdgeInsets.all(22),
        children: [
          const DemoNote(),
          const SizedBox(height: 32),
          Text(
            s.quantityLabel,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: s.increaseLabel,
                onPressed: quantity < 50
                    ? () => setState(() => quantity++)
                    : null,
                icon: const Icon(Icons.add),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text(
                  number(context, quantity),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              IconButton.filledTonal(
                tooltip: s.decreaseLabel,
                onPressed: quantity > 1
                    ? () => setState(() => quantity--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Surface(
            child: Column(
              children: [
                ListTile(
                  title: Text(s.mealPrice),
                  trailing: Text(money(context, r.price)),
                ),
                const Divider(),
                ListTile(
                  title: Text(s.totalLabel),
                  trailing: Text(
                    money(context, r.price * quantity),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(s.fixedPriceHint),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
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

class ExternalPaymentPage extends ConsumerStatefulWidget {
  const ExternalPaymentPage({
    super.key,
    required this.restaurantId,
    required this.quantity,
  });
  final int restaurantId, quantity;
  @override
  ConsumerState<ExternalPaymentPage> createState() =>
      _ExternalPaymentPageState();
}

class _ExternalPaymentPageState extends ConsumerState<ExternalPaymentPage> {
  var confirmed = false;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(widget.restaurantId);
    return Scaffold(
      appBar: AppBar(title: Text(s.payRestaurant)),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const DemoNote(),
          Text(
            s.payRestaurant,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          Text(s.paymentInstructions),
          const SizedBox(height: 24),
          Surface(
            child: Column(
              children: [
                Text(r.name(language(context))),
                Text(
                  money(context, widget.quantity * r.price),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Text('${s.quantityLabel}: ${number(context, widget.quantity)}'),
              ],
            ),
          ),
          SectionHeading(s.simulatePayment),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.paymentReceived),
            value: confirmed,
            onChanged: (value) => setState(() => confirmed = value ?? false),
          ),
          Text(s.backendPending),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: confirmed
              ? () {
                  try {
                    final code = ref
                        .read(mealFlowProvider.notifier)
                        .activateSponsorship(
                          r.id,
                          widget.quantity,
                          paymentReceived: confirmed,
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
