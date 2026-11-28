// AI-assisted change: Ink tab bar, lazily built tabs with paused tickers, a full-screen map tab, the account avatar and optional hackathon assistant in the app bar, session restore in live mode, and a fade from onboarding into the chosen role.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import 'assistant_slot.dart';
import 'backend/app_backend.dart';
import '../shared/widgets/app_widgets.dart';
import '../features/auth/domain/models/app_role.dart';
import '../features/auth/presentation/welcome_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/azem/presentation/sponsor_home.dart';
import '../features/mazoom/presentation/guest_home.dart';
import '../features/restaurants/presentation/restaurant_home.dart';
import '../features/restaurants/presentation/discovery_page.dart';
import '../features/history/presentation/history_page.dart';
import '../features/meal_redemptions/presentation/meal_code_page.dart';
import '../features/restaurants/presentation/restaurant_actions_page.dart';
import '../features/meal_sponsorships/providers/meal_flow_providers.dart';

/// Live mode: restores a saved Supabase session once at start-up, so a
/// returning user skips onboarding. On-device mode has nothing to restore.
final sessionRestoreProvider = FutureProvider<bool>((ref) async {
  try {
    return await ref.read(appBackendProvider).restore();
  } catch (_) {
    // Offline or not configured: start at onboarding; sign-in reports errors.
    return false;
  }
});

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(mealFlowProvider.select((state) => state.role));
    final restoring =
        ref.watch(appBackendProvider).live &&
        ref.watch(sessionRestoreProvider).isLoading;
    if (restoring) return const _Splash();
    return AnimatedSwitcher(
      duration: AppMotion.of(context, const Duration(milliseconds: 460)),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: .985, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: role == null
          ? const WelcomePage(key: ValueKey('welcome'))
          : _RoleShell(key: ValueKey(role), role: role),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandLogo(width: 150),
          SizedBox(height: 28),
          SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.olive,
            ),
          ),
        ],
      ),
    ),
  );
}

class _RoleShell extends ConsumerStatefulWidget {
  const _RoleShell({super.key, required this.role});
  final AppRole role;
  @override
  ConsumerState<_RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<_RoleShell> {
  var tab = 0;
  final visited = <int>{0};

  void _select(int index) {
    if (index == tab) return;
    HapticFeedback.selectionClick();
    setState(() {
      tab = index;
      visited.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final role = widget.role;
    final assistant = ref.watch(assistantEntryProvider);
    final state = ref.watch(mealFlowProvider);
    Widget page(int index) => switch (index) {
      0 => switch (role) {
        AppRole.sponsor => SponsorHome(onDiscover: () => _select(1)),
        AppRole.guest => GuestHome(onDiscover: () => _select(1)),
        AppRole.restaurant => const RestaurantHome(),
      },
      1 =>
        role == AppRole.restaurant
            ? const GuestScanPage(embedded: true)
            : const DiscoveryPage(),
      2 =>
        role == AppRole.guest
            ? (state.guestCode == null
                  ? EmptyState(
                      icon: Icons.qr_code_2,
                      title: s.noActiveCode,
                      message: s.noActiveCodeHint,
                      action: FilledButton(
                        onPressed: () => _select(1),
                        child: Text(s.viewRestaurants),
                      ),
                    )
                  : MealCodePage(code: state.guestCode!, embedded: true))
            : const HistoryPage(),
      _ => const ProfilePage(),
    };
    final items = [
      (Icons.home_outlined, Icons.home, s.homeLabel),
      role == AppRole.restaurant
          ? (Icons.qr_code_scanner, Icons.qr_code_scanner, s.scanLabel)
          : (Icons.map_outlined, Icons.map, s.restaurantsLabel),
      role == AppRole.guest
          ? (Icons.qr_code_2, Icons.qr_code_2, s.showCode)
          : (
              Icons.receipt_long_outlined,
              Icons.receipt_long,
              role == AppRole.sponsor ? s.myInvitations : s.historyLabel,
            ),
      (
        Icons.person_outline,
        Icons.person,
        role == AppRole.restaurant ? s.settingsLabel : s.profileLabel,
      ),
    ];
    final titles = [
      s.homeLabel,
      items[1].$3,
      role == AppRole.guest ? s.codeTitle : items[2].$3,
      items[3].$3,
    ];
    // The map runs edge to edge and carries its own floating controls.
    final fullBleed = tab == 1 && role != AppRole.restaurant;
    return Scaffold(
      appBar: fullBleed
          ? null
          : AppBar(
              toolbarHeight: 64,
              titleSpacing: 20,
              title: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.quick),
                child: tab == 0
                    ? const SizedBox(
                        key: ValueKey('logo'),
                        width: 86,
                        height: 44,
                        child: BrandLogo(),
                      )
                    : Text(titles[tab], key: ValueKey(tab)),
              ),
              actions: [
                if (assistant != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: IconButton(
                      tooltip: assistant.label(context),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: assistant.builder),
                      ),
                      icon: const Badge(
                        smallSize: 8,
                        backgroundColor: AppColors.olive,
                        child: Icon(Icons.forum_outlined),
                      ),
                    ),
                  ),
                if (tab != 3)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: Tooltip(
                      message: titles[3],
                      child: Pressable(
                        onTap: () => _select(3),
                        child: RoleBadgeAvatar(role: role, size: 42),
                      ),
                    ),
                  ),
              ],
            ),
      body: IndexedStack(
        index: tab,
        children: [
          for (var i = 0; i < 4; i++)
            TickerMode(
              enabled: i == tab,
              child: visited.contains(i) ? page(i) : const SizedBox.shrink(),
            ),
        ],
      ),
      bottomNavigationBar: _InkTabBar(
        selected: tab,
        items: items,
        onSelect: _select,
      ),
    );
  }
}

class _InkTabBar extends StatelessWidget {
  const _InkTabBar({
    required this.selected,
    required this.items,
    required this.onSelect,
  });
  final int selected;
  final List<(IconData, IconData, String)> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.base);
    return ColoredBox(
      color: AppColors.ink,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (final (i, (icon, activeIcon, label)) in items.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == selected,
                    button: true,
                    child: InkResponse(
                      onTap: () => onSelect(i),
                      radius: 36,
                      highlightColor: Colors.transparent,
                      splashColor: const Color(0x22FFFFFF),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: i == selected ? 1.08 : 1,
                            duration: duration,
                            curve: AppMotion.settle,
                            child: Icon(
                              i == selected ? activeIcon : icon,
                              size: 23,
                              color: i == selected
                                  ? AppColors.paper
                                  : const Color(0xFF8E8E88),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: i == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == selected
                                  ? AppColors.paper
                                  : const Color(0xFF8E8E88),
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            width: i == selected ? 16 : 0,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.sage,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
