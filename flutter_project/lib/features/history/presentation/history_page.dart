// AI-assisted change: Displays only local demo transactions actually performed, without invented recipient identities.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../auth/domain/models/app_role.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mealFlowProvider);
    final s = l10n(context);
    final events = state.history
        .where(
          (event) =>
              state.role == AppRole.restaurant ||
              event.purpose ==
                  (state.role == AppRole.guest
                      ? CodePurpose.redemption
                      : CodePurpose.sponsorship),
        )
        .toList();
    if (events.isEmpty) {
      return EmptyState(title: s.emptyHistory, message: s.emptyHistoryHint);
    }
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        for (final event in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ref
                        .read(restaurantRepositoryProvider)
                        .find(event.restaurantId)
                        .name(language(context)),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    event.purpose == CodePurpose.sponsorship
                        ? s.sponsorHistoryLabel
                        : s.redemptionHistoryLabel,
                  ),
                  Text(
                    '${s.quantityLabel}: ${number(context, event.quantity)}',
                  ),
                  if (event.mealId != null)
                    Text(
                      ref
                          .read(restaurantRepositoryProvider)
                          .find(event.restaurantId)
                          .meals
                          .firstWhere((meal) => meal.id == event.mealId)
                          .name(language(context)),
                    ),
                  if (event.purpose == CodePurpose.sponsorship)
                    Text(
                      '${s.totalLabel}: ${money(context, ref.read(restaurantRepositoryProvider).find(event.restaurantId).price * event.quantity)}',
                    ),
                  Text(
                    DateFormat.yMMMd(
                      language(context),
                    ).add_jm().format(event.date),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
