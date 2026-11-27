// AI-assisted change: Restaurant details with a collapsing photo header, a three-fact strip, radio-style dish selection and a small location map, keeping one fixed price and the guest code rules.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../auth/domain/models/app_role.dart';
import '../../../app/backend/app_backend.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../meal_sponsorships/presentation/sponsorship_page.dart';
import '../../meal_redemptions/presentation/meal_code_page.dart';
import '../domain/models/restaurant.dart';

class RestaurantPage extends ConsumerStatefulWidget {
  const RestaurantPage({super.key, required this.restaurantId});
  final int restaurantId;
  @override
  ConsumerState<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends ConsumerState<RestaurantPage> {
  String? selected;
  var _busy = false;

  Future<void> _act(Restaurant r, bool isGuest) async {
    if (!isGuest) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SponsorshipPage(restaurantId: r.id)),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final code = await ref
          .read(appBackendProvider)
          .issueGuestCode(r.id, selected!);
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
    final state = ref.watch(mealFlowProvider);
    final r = ref.watch(restaurantRepositoryProvider).find(widget.restaurantId);
    final isGuest = state.role == AppRole.guest;
    final available = state.inventory[r.id] ?? 0;
    final canAct =
        r.open &&
        (!isGuest ||
            (available > 0 && state.allowance > 0 && selected != null));
    final (statusLabel, statusColor) = restaurantStatus(context, r, available);
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: 280 - topInset.clamp(0, 40),
            backgroundColor: AppColors.paper,
            foregroundColor: AppColors.ink,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: AppColors.paper,
                shape: const CircleBorder(),
                child: BackButton(onPressed: () => Navigator.maybePop(context)),
              ),
            ),
            title: _CollapsedTitle(text: r.name(language(context))),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Image.asset(
                r.image,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                color: r.open ? null : const Color(0x88FFFFFF),
                colorBlendMode: r.open ? null : BlendMode.lighten,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        r.name(language(context)),
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                    if (r.original) ...[
                      const SizedBox(width: 8),
                      Tooltip(
                        message: s.originalRestaurants,
                        child: const Icon(
                          Icons.verified_outlined,
                          color: AppColors.clay,
                          size: 22,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${r.area(language(context))} · ${number(context, r.distanceKm)} ${s.kilometers}',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: AppColors.line),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _Fact(
                          label: s.mealPrice,
                          value: money(context, r.price),
                        ),
                        const VerticalDivider(),
                        _Fact(
                          label: s.restaurantBalance,
                          value: number(context, available),
                        ),
                        const VerticalDivider(),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 12,
                            ),
                            child: StatusDot(
                              label: r.open ? s.openNow : statusLabel,
                              color: r.open ? AppColors.olive : statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  s.menuTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  s.uniformPrice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                for (final meal in r.meals)
                  _MealRow(
                    name: meal.name(language(context)),
                    description: meal.description(language(context)),
                    image: meal.image,
                    unavailableLabel: meal.available ? null : s.unavailableMeal,
                    selectable: isGuest && meal.available && r.open,
                    selected: selected == meal.id,
                    selectedLabel: s.selectedMeal,
                    onTap: () => setState(() => selected = meal.id),
                  ),
                const SizedBox(height: 28),
                Text(
                  s.locationLabel,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  r.area(language(context)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                _LocationMap(restaurant: r),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: FilledButton(
            onPressed: canAct && !_busy ? () => _act(r, isGuest) : null,
            child: Text(
              !r.open
                  ? s.closedNow
                  : isGuest
                  ? selected == null
                        ? s.chooseMeal
                        : s.issueCode
                  : s.inviteMeal,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the restaurant name in the toolbar only once the photo has scrolled
/// away, so the expanded header stays a clean image.
class _CollapsedTitle extends StatelessWidget {
  const _CollapsedTitle({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    var t = 1.0;
    if (settings != null && settings.maxExtent > settings.minExtent) {
      t =
          1 -
          ((settings.currentExtent - settings.minExtent) /
                  (settings.maxExtent - settings.minExtent))
              .clamp(0.0, 1.0);
    }
    return Opacity(opacity: ((t - .7) / .3).clamp(0.0, 1.0), child: Text(text));
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsetsDirectional.only(end: 10, start: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.name,
    required this.description,
    required this.image,
    required this.unavailableLabel,
    required this.selectable,
    required this.selected,
    required this.selectedLabel,
    required this.onTap,
  });
  final String name, description, image, selectedLabel;
  final String? unavailableLabel;
  final bool selectable, selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.quick);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: selectable,
      child: Pressable(
        onTap: selectable ? onTap : null,
        scale: .985,
        child: AnimatedContainer(
          duration: duration,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected ? AppColors.oliveSoft : AppColors.paper,
            borderRadius: BorderRadius.circular(AppRadii.large - 6),
            border: Border.all(
              color: selected ? AppColors.olive : AppColors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              FramedPhoto(
                image,
                width: 76,
                height: 76,
                radius: AppRadii.large - 16,
                dim: unavailableLabel != null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (unavailableLabel != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: StatusDot(
                          label: unavailableLabel!,
                          color: AppColors.clay,
                        ),
                      ),
                  ],
                ),
              ),
              if (selectable) ...[
                const SizedBox(width: 10),
                Semantics(
                  label: selected ? selectedLabel : null,
                  child: AnimatedContainer(
                    duration: duration,
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? AppColors.olive : Colors.transparent,
                      border: Border.all(
                        color: selected ? AppColors.olive : AppColors.ink,
                        width: 1.5,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: duration,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: selected
                          ? const Icon(
                              Icons.check,
                              key: ValueKey(true),
                              size: 16,
                              color: AppColors.paper,
                            )
                          : const SizedBox.shrink(key: ValueKey(false)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A still map centred on the restaurant. Gestures are off so the page
/// scrolls normally over it.
class _LocationMap extends StatelessWidget {
  const _LocationMap({required this.restaurant});
  final Restaurant restaurant;
  @override
  Widget build(BuildContext context) {
    final point = LatLng(restaurant.latitude, restaurant.longitude);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.large - 4),
        child: SizedBox(
          height: 170,
          child: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: point,
                  initialZoom: 15,
                  backgroundColor: AppColors.mist,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'app.ezwitti.demo',
                    tileBuilder: (context, tile, _) => ColorFiltered(
                      colorFilter: const ColorFilter.matrix([
                        .16, .5, .05, 0, 66, //
                        .16, .5, .05, 0, 66,
                        .16, .5, .05, 0, 64,
                        0, 0, 0, 1, 0,
                      ]),
                      child: tile,
                    ),
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 44,
                        height: 44,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.paper,
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.restaurant,
                            size: 18,
                            color: AppColors.paper,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const PositionedDirectional(
                bottom: 6,
                end: 8,
                child: Text(
                  '© OpenStreetMap contributors',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 9.5, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
