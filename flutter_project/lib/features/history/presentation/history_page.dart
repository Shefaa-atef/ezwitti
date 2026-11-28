// AI-assisted change: Displays only local transactions actually performed, as hairline ledger rows with sponsorships marked in clay and meals in olive.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../../core/theme/app_theme.dart';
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
    final repository = ref.read(restaurantRepositoryProvider);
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
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: s.emptyHistory,
        message: s.emptyHistoryHint,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: events.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final event = events[index];
        final r = repository.find(event.restaurantId);
        final sponsorship = event.purpose == CodePurpose.sponsorship;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: sponsorship ? AppColors.claySoft : AppColors.oliveSoft,
                ),
                child: Icon(
                  sponsorship ? Icons.favorite_outline : Icons.restaurant,
                  size: 19,
                  color: sponsorship ? AppColors.clay : AppColors.olive,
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
                      sponsorship
                          ? s.sponsorHistoryLabel
                          : s.redemptionHistoryLabel,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    if (event.mealId != null)
                      Text(
                        r.meals
                            .firstWhere((meal) => meal.id == event.mealId)
                            .name(language(context)),
                      ),
                    Text(
                      DateFormat.yMMMd(
                        language(context),
                      ).add_jm().format(event.date),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '× ${number(context, event.quantity)}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (sponsorship)
                    Text(
                      money(context, r.price * event.quantity, r.currency),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
