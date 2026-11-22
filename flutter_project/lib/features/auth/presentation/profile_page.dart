// AI-assisted change: Keeps language persistence and transparent role switching available in the native demo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../l10n/language_vm/language_providers.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../domain/models/app_role.dart';
import '../../history/presentation/history_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final role = ref.watch(mealFlowProvider).role!;
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const BrandLogo(width: 110),
        const SizedBox(height: 24),
        Text(
          roleName(context, role),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Text(s.backendPending),
        if (role == AppRole.guest)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history),
            title: Text(s.historyLabel),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(s.historyLabel)),
                  body: const HistoryPage(),
                ),
              ),
            ),
          ),
        SectionHeading(s.languageLabel),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'ar', label: Text('العربية')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {language(context)},
          onSelectionChanged: (value) =>
              ref.read(languageVmProvider).changeLanguage(value.first),
        ),
        SectionHeading(s.changeRole),
        for (final option in AppRole.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton(
              onPressed: () =>
                  ref.read(mealFlowProvider.notifier).chooseRole(option),
              child: Text(roleName(context, option)),
            ),
          ),
      ],
    );
  }
}
