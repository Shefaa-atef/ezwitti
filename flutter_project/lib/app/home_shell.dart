// AI-assisted change: Provides native, role-specific navigation around the shared Flutter experience.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/widgets/app_widgets.dart';
import '../features/auth/domain/models/app_role.dart';
import '../features/auth/presentation/welcome_page.dart';
import '../features/auth/presentation/profile_page.dart';
import '../features/azem/presentation/sponsor_home.dart';
import '../features/mazoom/presentation/guest_home.dart';
import '../features/restaurants/presentation/restaurant_home.dart';
import '../features/restaurants/presentation/discovery_page.dart';
import '../features/history/presentation/history_page.dart';
import '../features/meal_redemptions/presentation/meal_code_page.dart';
import '../features/restaurants/presentation/restaurant_actions_page.dart';
import '../features/meal_sponsorships/providers/meal_flow_providers.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(mealFlowProvider.select((state) => state.role));
    return role == null
        ? const WelcomePage()
        : _RoleShell(key: ValueKey(role), role: role);
  }
}

class _RoleShell extends ConsumerStatefulWidget {
  const _RoleShell({super.key, required this.role});
  final AppRole role;
  @override
  ConsumerState<_RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<_RoleShell> {
  var tab = 0;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final role = widget.role;
    final state = ref.watch(mealFlowProvider);
    final home = switch (role) {
      AppRole.sponsor => SponsorHome(onDiscover: () => setState(() => tab = 1)),
      AppRole.guest => GuestHome(onDiscover: () => setState(() => tab = 1)),
      AppRole.restaurant => const RestaurantHome(),
    };
    final second = role == AppRole.restaurant
        ? const GuestScanPage(embedded: true)
        : const DiscoveryPage();
    final third = role == AppRole.guest
        ? (state.guestCode == null
              ? EmptyState(
                  title: s.noActiveCode,
                  message: s.noActiveCodeHint,
                  action: FilledButton(
                    onPressed: () => setState(() => tab = 1),
                    child: Text(s.viewRestaurants),
                  ),
                )
              : MealCodePage(code: state.guestCode!, embedded: true))
        : const HistoryPage();
    final titles = [
      s.homeLabel,
      role == AppRole.restaurant ? s.scanLabel : s.restaurantsLabel,
      role == AppRole.guest
          ? s.codeTitle
          : role == AppRole.sponsor
          ? s.myInvitations
          : s.historyLabel,
      role == AppRole.restaurant ? s.settingsLabel : s.profileLabel,
    ];
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 18),
          child: BrandLogo(),
        ),
        title: Text(titles[tab]),
        actions: [
          IconButton(
            tooltip: s.profileLabel,
            icon: const Icon(Icons.person_outline),
            onPressed: () => setState(() => tab = 3),
          ),
        ],
      ),
      body: Column(
        children: [
          const DemoNote(),
          Expanded(
            child: IndexedStack(
              index: tab,
              children: [home, second, third, const ProfilePage()],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: s.homeLabel,
          ),
          NavigationDestination(
            icon: Icon(
              role == AppRole.restaurant
                  ? Icons.qr_code_scanner
                  : Icons.map_outlined,
            ),
            label: role == AppRole.restaurant
                ? s.scanLabel
                : s.restaurantsLabel,
          ),
          NavigationDestination(
            icon: Icon(role == AppRole.guest ? Icons.qr_code_2 : Icons.history),
            label: role == AppRole.guest
                ? s.showCode
                : role == AppRole.sponsor
                ? s.myInvitations
                : s.historyLabel,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: role == AppRole.restaurant
                ? s.settingsLabel
                : s.profileLabel,
          ),
        ],
      ),
    );
  }
}
