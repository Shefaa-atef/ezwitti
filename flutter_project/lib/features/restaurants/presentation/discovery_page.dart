// AI-assisted change: Adds native restaurant search, availability filtering and an honestly illustrative map/list toggle.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../domain/models/restaurant.dart';
import 'restaurant_page.dart';

class DiscoveryPage extends ConsumerStatefulWidget {
  const DiscoveryPage({super.key});
  @override
  ConsumerState<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends ConsumerState<DiscoveryPage> {
  final search = TextEditingController();
  var query = '';
  var availableOnly = false;
  var mapView = true;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final state = ref.watch(mealFlowProvider);
    final restaurants = ref
        .watch(restaurantRepositoryProvider)
        .restaurants
        .where(
          (r) =>
              (!availableOnly || (r.open && state.inventory[r.id]! > 0)) &&
              '${r.nameAr} ${r.nameEn} ${r.areaAr} ${r.areaEn}'
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .toList();
    void open(Restaurant r) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RestaurantPage(restaurantId: r.id)),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
          child: TextField(
            controller: search,
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: s.searchRestaurants,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: s.clearSearch,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        search.clear();
                        setState(() => query = '');
                      },
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              FilterChip(
                label: Text(s.availableNow),
                selected: availableOnly,
                onSelected: (value) => setState(() => availableOnly = value),
              ),
              const Spacer(),
              IconButton(
                tooltip: s.mapLabel,
                isSelected: mapView,
                icon: const Icon(Icons.map_outlined),
                onPressed: () => setState(() => mapView = true),
              ),
              IconButton(
                tooltip: s.listLabel,
                isSelected: !mapView,
                icon: const Icon(Icons.view_list_outlined),
                onPressed: () => setState(() => mapView = false),
              ),
            ],
          ),
        ),
        Expanded(
          child: restaurants.isEmpty
              ? EmptyState(
                  title: s.emptyResults,
                  message: s.searchRestaurants,
                  action: OutlinedButton(
                    onPressed: () {
                      search.clear();
                      setState(() {
                        query = '';
                        availableOnly = false;
                      });
                    },
                    child: Text(s.clearSearch),
                  ),
                )
              : mapView
              ? _RestaurantMap(
                  restaurants: restaurants,
                  inventory: state.inventory,
                  onOpen: open,
                )
              : ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    for (final r in restaurants)
                      RestaurantCard(
                        restaurant: r,
                        available: state.inventory[r.id]!,
                        onTap: () => open(r),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _RestaurantMap extends StatefulWidget {
  const _RestaurantMap({
    required this.restaurants,
    required this.inventory,
    required this.onOpen,
  });
  final List<Restaurant> restaurants;
  final Map<int, int> inventory;
  final ValueChanged<Restaurant> onOpen;
  @override
  State<_RestaurantMap> createState() => _RestaurantMapState();
}

class _RestaurantMapState extends State<_RestaurantMap> {
  int? selected;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final chosen = widget.restaurants
        .where((r) => r.id == selected)
        .firstOrNull;
    const positions = [
      Offset(.16, .19),
      Offset(.60, .12),
      Offset(.36, .39),
      Offset(.68, .47),
    ];
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _MapPainter())),
          PositionedDirectional(
            top: 12,
            start: 16,
            child: Chip(
              label: Text(
                s.demoMapCaption,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          for (final r in widget.restaurants)
            Positioned(
              left: positions[r.id - 1].dx * (box.maxWidth - 70),
              top: 54 + positions[r.id - 1].dy * (box.maxHeight - 100),
              child: Semantics(
                label: r.name(language(context)),
                button: true,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: r.open && widget.inventory[r.id]! > 0
                        ? AppColors.green
                        : AppColors.sage,
                    foregroundColor: r.open && widget.inventory[r.id]! > 0
                        ? Colors.white
                        : AppColors.ink,
                    side: BorderSide(
                      color: r.original ? AppColors.wood : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  onPressed: () => setState(() => selected = r.id),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.restaurant, size: 17),
                      const SizedBox(width: 4),
                      Text(number(context, widget.inventory[r.id]!)),
                    ],
                  ),
                ),
              ),
            ),
          if (chosen != null)
            PositionedDirectional(
              bottom: 4,
              start: 16,
              end: 16,
              child: RestaurantCard(
                restaurant: chosen,
                available: widget.inventory[chosen.id]!,
                onTap: () => widget.onOpen(chosen),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFECEBE5),
    );
    final park = Paint()..color = const Color(0xFFDCE5D5);
    canvas.drawOval(
      Rect.fromLTWH(size.width * .1, size.height * .35, 100, 85),
      park,
    );
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    for (final y in [.25, .55, .8]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * (y - .08)),
        road,
      );
    }
    for (final x in [.2, .55, .85]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * (x - .1), size.height),
        road,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
