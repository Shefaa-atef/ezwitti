// AI-assisted change: Renders native QR widgets with separate purposes, visible expiry and explicit local-only simulation actions.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';

class MealCodePage extends ConsumerStatefulWidget {
  const MealCodePage({super.key, required this.code, this.embedded = false});
  final MealCode code;
  final bool embedded;
  @override
  ConsumerState<MealCodePage> createState() => _MealCodePageState();
}

class _MealCodePageState extends ConsumerState<MealCodePage> {
  late MealCode code;
  Timer? ticker;
  @override
  void initState() {
    super.initState();
    code = widget.code;
    _startTicker();
  }

  void _startTicker() {
    ticker?.cancel();
    // Expiry is validated by the view model clock, not by this visual countdown.
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(covariant MealCodePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code.id != widget.code.id) {
      code = widget.code;
      _startTicker();
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(mealFlowProvider.notifier);
    final s = l10n(context);
    final r = vm.restaurant(code.restaurantId);
    final guest = code.purpose == CodePurpose.redemption;
    final remaining = vm.secondsLeft(code);
    final expired = remaining == 0;
    final title = guest ? s.codeTitle : s.activateSponsorCode;
    final content = ListView(
      padding: const EdgeInsets.all(22),
      children: [
        if (!widget.embedded) const DemoNote(),
        Text(
          r.name(language(context)),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          guest
              ? r.meals
                    .firstWhere((m) => m.id == code.mealId)
                    .name(language(context))
              : '${s.quantityLabel}: ${number(context, code.quantity)}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Surface(
          child: LayoutBuilder(
            builder: (context, box) => Center(
              child: expired
                  ? const Padding(
                      padding: EdgeInsets.all(55),
                      child: Icon(
                        Icons.timer_off_outlined,
                        size: 80,
                        color: AppColors.muted,
                      ),
                    )
                  : QrImageView(
                      data: code.payload,
                      size: math.min(232.0, box.maxWidth),
                      semanticsLabel: '${s.demoLabel}: $title',
                    ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          expired ? s.codeExpired : s.expiresLabel,
          textAlign: TextAlign.center,
        ),
        if (!expired)
          Text(
            '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        const SizedBox(height: 16),
        Text(
          guest ? s.qrInstructions : s.sponsorQrInstructions,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            try {
              if (expired) {
                final renewed = guest
                    ? vm.issueGuestCode(r.id, code.mealId!)
                    : vm.activateSponsorship(
                        r.id,
                        code.quantity,
                        paymentReceived: true,
                      );
                setState(() => code = renewed);
                return;
              }
              final event = guest
                  ? vm.redeemGuest(code.id, r.id)
                  : vm.completeSponsorship(code.id, r.id);
              final route = MaterialPageRoute<void>(
                builder: (_) => MealReceiptPage(event: event),
              );
              if (widget.embedded) {
                Navigator.push(context, route);
              } else {
                Navigator.pushReplacement(context, route);
              }
            } on FlowFailure catch (error) {
              showFlowError(context, error);
            }
          },
          child: Text(
            expired
                ? s.renewCode
                : guest
                ? s.simulateRedemption
                : s.simulateSponsorScan,
          ),
        ),
      ],
    );
    return widget.embedded
        ? content
        : Scaffold(
            appBar: AppBar(title: Text(title)),
            body: content,
          );
  }
}

class MealReceiptPage extends ConsumerWidget {
  const MealReceiptPage({super.key, required this.event});
  final MealEvent event;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(event.restaurantId);
    final guest = event.purpose == CodePurpose.redemption;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const DemoNote(),
          const SizedBox(height: 28),
          const CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.sage,
            child: Icon(Icons.check, color: AppColors.green, size: 36),
          ),
          const SizedBox(height: 24),
          Text(
            guest ? s.successRedemption : s.successSponsorship,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 24),
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  r.name(language(context)),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (guest)
                  Text(
                    r.meals
                        .firstWhere((m) => m.id == event.mealId)
                        .name(language(context)),
                  ),
                Text('${s.quantityLabel}: ${number(context, event.quantity)}'),
                if (!guest)
                  Text(
                    '${s.totalLabel}: ${money(context, event.quantity * r.price)}',
                  ),
                if (guest)
                  Text(
                    s.remainingCount(
                      number(context, ref.watch(mealFlowProvider).allowance),
                    ),
                  ),
                Text(
                  DateFormat.yMMMd(
                    language(context),
                  ).add_jm().format(event.date),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: Text(s.common_done),
          ),
        ],
      ),
    );
  }
}
