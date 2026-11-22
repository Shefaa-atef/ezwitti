// AI-assisted change: Replaces the placeholder with a short, Arabic-first native introduction and the three role choices.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/language_vm/language_providers.dart';
import '../domain/models/app_role.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});
  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  var step = 0;
  var showRoles = false;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final titles = [s.welcomeHeading, s.discoverHeading, s.simpleHeading];
    final captions = [s.welcomeMessage, s.discoverMessage, s.simpleMessage];
    final images = [
      'jordanian-table.png',
      'storefront.png',
      'chicken-rice.png',
    ];
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 18),
          child: BrandLogo(),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: s.languageLabel,
            icon: const Icon(Icons.language),
            onSelected: ref.read(languageVmProvider).changeLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ar', child: Text('العربية')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          if (!showRoles)
            TextButton(
              onPressed: () => setState(() => showRoles = true),
              child: Text(s.skipLabel),
            ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 44,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DemoNote(),
                  const SizedBox(height: 12),
                  if (showRoles) ...[
                    Text(
                      s.chooseRole,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 24),
                    for (final role in AppRole.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _RoleCard(role: role),
                      ),
                  ] else ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/${images[step]}',
                        height: (constraints.maxHeight * .42).clamp(170, 310),
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      titles[step],
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      captions[step],
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Container(
                            margin: const EdgeInsets.all(4),
                            width: 24,
                            height: 4,
                            decoration: BoxDecoration(
                              color: i == step
                                  ? AppColors.green
                                  : AppColors.sage,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => setState(() {
                        if (step < 2) {
                          step++;
                        } else {
                          showRoles = true;
                        }
                      }),
                      child: Text(step < 2 ? s.nextLabel : s.startLabel),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends ConsumerWidget {
  const _RoleCard({required this.role});
  final AppRole role;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final hint = switch (role) {
      AppRole.sponsor => s.roleSponsorHint,
      AppRole.guest => s.roleGuestHint,
      AppRole.restaurant => s.roleRestaurantHint,
    };
    final icon = switch (role) {
      AppRole.sponsor => Icons.favorite_outline,
      AppRole.guest => Icons.restaurant_outlined,
      AppRole.restaurant => Icons.storefront_outlined,
    };
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => ref.read(mealFlowProvider.notifier).chooseRole(role),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Icon(icon, size: 30, color: AppColors.green),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roleName(context, role),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(hint),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
