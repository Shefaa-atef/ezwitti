// AI-assisted change: Full-screen OpenStreetMap discovery with a floating search bar and colour-filled filters, teardrop photo pins with coloured stock badges, a pulsing selected pin with a name card, and a draggable sheet whose card carousel stays in sync with the camera.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../domain/models/restaurant.dart';
import 'restaurant_page.dart';

/// Standard OpenStreetMap tiles. They need a network connection; the sheet's
/// list keeps working without them. A production build should use a tile
/// provider with its own usage agreement rather than the community servers.
const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Turns the colour map into soft graphite on paper so the photo pins carry
/// all the colour.
const _paperTiles = ColorFilter.matrix([
  .16, .5, .05, 0, 66, //
  .16, .5, .05, 0, 66,
  .16, .5, .05, 0, 64,
  0, 0, 0, 1, 0,
]);

/// Height of the sheet's resting state: handle, header and card carousel.
const _peekHeight = 292.0;
const _cardHeight = 204.0;

class DiscoveryPage extends ConsumerStatefulWidget {
  const DiscoveryPage({super.key});
  @override
  ConsumerState<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends ConsumerState<DiscoveryPage>
    with SingleTickerProviderStateMixin {
  final search = TextEditingController();
  final _map = MapController();
  final _cards = PageController(viewportFraction: .74);
  final _sheet = DraggableScrollableController();
  late final _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  VoidCallback? _flyTick;
  var query = '';
  var availableOnly = false;
  var originalsOnly = false;
  var _index = 0;
  var _tilesFailed = false;
  var _shownIds = '';
  var _sheetPeek = .36;

  @override
  void dispose() {
    search.dispose();
    _fly.dispose();
    _cards.dispose();
    _sheet.dispose();
    _map.dispose();
    super.dispose();
  }

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  static LatLng _point(Restaurant r) => LatLng(r.latitude, r.longitude);

  CameraFit _fitAll(List<Restaurant> restaurants, double top) =>
      CameraFit.coordinates(
        coordinates: [for (final r in restaurants) _point(r)],
        padding: EdgeInsets.fromLTRB(60, top + 150, 60, _peekHeight + 30),
        maxZoom: 15,
      );

  void _reset() {
    search.clear();
    setState(() {
      query = '';
      availableOnly = false;
      originalsOnly = false;
    });
  }

  void _stopFlying() {
    if (_flyTick != null) _fly.removeListener(_flyTick!);
    _flyTick = null;
  }

  void _flyTo(LatLng target, double zoom) {
    _stopFlying();
    // Keep the pin in the open band between the search bar and the sheet.
    const offset = Offset(0, -_peekHeight / 2 + 60);
    if (_reduceMotion) {
      _map.move(target, zoom, offset: offset);
      return;
    }
    final camera = _map.camera;
    final from = camera.center;
    final curve = CurvedAnimation(parent: _fly, curve: Curves.easeInOutCubic);
    final z = Tween(begin: camera.zoom, end: zoom);
    // Long hops (another city or country) pull back mid-flight, like a
    // plane climbing, instead of sliding across the world at street zoom.
    // Zoom 11 shows about 20 km across a phone; each halving zooms out one.
    final hopKm = const Distance().as(LengthUnit.Kilometer, from, target);
    final cruise = hopKm < 20
        ? double.infinity
        : (11 - math.log(hopKm / 20) / math.ln2).clamp(3.0, 11.0);
    _flyTick = () {
      final t = curve.value;
      final straight = z.evaluate(curve);
      final climb = math.sin(math.pi * t);
      _map.move(
        LatLng(
          from.latitude + (target.latitude - from.latitude) * t,
          from.longitude + (target.longitude - from.longitude) * t,
        ),
        cruise < straight ? straight - (straight - cruise) * climb : straight,
        offset: offset * t,
      );
    };
    _fly
      ..addListener(_flyTick!)
      ..forward(from: 0);
  }

  void _onCardChanged(List<Restaurant> restaurants, int index) {
    HapticFeedback.selectionClick();
    setState(() => _index = index);
    final zoom = _map.camera.zoom < 14 ? 14.5 : _map.camera.zoom;
    _flyTo(_point(restaurants[index]), zoom);
  }

  void _selectPin(List<Restaurant> restaurants, int index) {
    if (index == _index) {
      _open(restaurants[index]);
      return;
    }
    if (_sheet.isAttached && _sheet.size > _sheetPeek + .05) {
      _sheet.animateTo(
        _sheetPeek,
        duration: AppMotion.base,
        curve: Curves.easeOutCubic,
      );
    }
    if (_reduceMotion || !_cards.hasClients) {
      if (_cards.hasClients) _cards.jumpToPage(index);
      _onCardChanged(restaurants, index);
    } else {
      _cards.animateToPage(
        index,
        duration: AppMotion.base,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _open(Restaurant r) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => RestaurantPage(restaurantId: r.id)),
  );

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
              (!originalsOnly || r.original) &&
              '${r.nameAr} ${r.nameEn} ${r.areaAr} ${r.areaEn}'
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .toList();
    final topInset = MediaQuery.paddingOf(context).top;
    final ids = restaurants.map((r) => r.id).join(',');
    if (ids != _shownIds) {
      final first = _shownIds.isEmpty;
      _shownIds = ids;
      _index = 0;
      if (!first && restaurants.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_cards.hasClients) _cards.jumpToPage(0);
          _stopFlying();
          _map.fitCamera(_fitAll(restaurants, topInset));
        });
      }
    }
    final selected = restaurants.isEmpty
        ? 0
        : _index.clamp(0, restaurants.length - 1);

    return LayoutBuilder(
      builder: (context, box) {
        _sheetPeek = (_peekHeight / box.maxHeight).clamp(.2, .6);
        return Stack(
          children: [
            Positioned.fill(
              child: RestaurantMap(
                controller: _map,
                restaurants: restaurants,
                inventory: state.inventory,
                selected: selected,
                initialFit: restaurants.isEmpty
                    ? null
                    : _fitAll(restaurants, topInset),
                onPin: (i) => _selectPin(restaurants, i),
                onTilesFailed: () {
                  if (!_tilesFailed && mounted) {
                    setState(() => _tilesFailed = true);
                  }
                },
              ),
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _SearchBar(
                              controller: search,
                              query: query,
                              onChanged: (value) =>
                                  setState(() => query = value),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _RoundButton(
                            tooltip: s.showAllOnMap,
                            icon: Icons.zoom_out_map,
                            onTap: restaurants.isEmpty
                                ? null
                                : () {
                                    _stopFlying();
                                    _map.fitCamera(
                                      _fitAll(restaurants, topInset),
                                    );
                                  },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          children: [
                            _FilterToggle(
                              label: s.availableNow,
                              icon: Icons.restaurant,
                              tint: AppColors.olive,
                              selected: availableOnly,
                              onChanged: (value) =>
                                  setState(() => availableOnly = value),
                            ),
                            const SizedBox(width: 8),
                            _FilterToggle(
                              label: s.originalRestaurants,
                              icon: Icons.verified_outlined,
                              tint: AppColors.clay,
                              selected: originalsOnly,
                              onChanged: (value) =>
                                  setState(() => originalsOnly = value),
                            ),
                          ],
                        ),
                      ),
                      if (_tilesFailed) ...[
                        const SizedBox(height: 10),
                        _OfflineNotice(text: s.mapOffline),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            DraggableScrollableSheet(
              controller: _sheet,
              initialChildSize: _sheetPeek,
              minChildSize: _sheetPeek,
              maxChildSize: .94,
              snap: true,
              snapSizes: [_sheetPeek, .94],
              builder: (context, scroll) => _ResultsSheet(
                scroll: scroll,
                cards: _cards,
                restaurants: restaurants,
                inventory: state.inventory,
                selected: selected,
                onCardChanged: (i) => _onCardChanged(restaurants, i),
                onOpen: _open,
                onReset: _reset,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.query,
    required this.onChanged,
  });
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppRadii.large - 6),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 2),
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          hintText: s.searchRestaurants,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: s.clearSearch,
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });
  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.ink,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Color(0x26000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(minimumSize: const Size(54, 54)),
      icon: Icon(icon, color: AppColors.paper),
    ),
  );
}

class _FilterToggle extends StatelessWidget {
  const _FilterToggle({
    required this.label,
    required this.icon,
    required this.tint,
    required this.selected,
    required this.onChanged,
  });
  final String label;
  final IconData icon;

  /// Icon colour while the filter is off; it names what the filter keeps.
  final Color tint;
  final bool selected;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.quick);
    final fg = selected ? AppColors.paper : AppColors.ink;
    return Semantics(
      toggled: selected,
      button: true,
      child: Pressable(
        onTap: () => onChanged(!selected),
        child: AnimatedContainer(
          duration: duration,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? tint : AppColors.paper,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? Icons.check : icon,
                size: 16,
                color: selected ? fg : tint,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(AppRadii.medium),
    ),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_outlined, size: 18, color: AppColors.paper),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.paper,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The resting sheet shows a carousel of restaurant photo cards; pulled up,
/// it lists every restaurant.
class _ResultsSheet extends StatelessWidget {
  const _ResultsSheet({
    required this.scroll,
    required this.cards,
    required this.restaurants,
    required this.inventory,
    required this.selected,
    required this.onCardChanged,
    required this.onOpen,
    required this.onReset,
  });
  final ScrollController scroll;
  final PageController cards;
  final List<Restaurant> restaurants;
  final Map<int, int> inventory;
  final int selected;
  final ValueChanged<int> onCardChanged;
  final ValueChanged<Restaurant> onOpen;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    const radius = BorderRadius.vertical(
      top: Radius.circular(AppRadii.large + 6),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: ListView(
          controller: scroll,
          padding: EdgeInsets.zero,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
              child: Text(
                s.restaurantsCount(number(context, restaurants.length)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (restaurants.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.emptyResults,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: onReset,
                      child: Text(s.clearSearch),
                    ),
                  ],
                ),
              )
            else ...[
              SizedBox(
                height: _cardHeight,
                child: PageView.builder(
                  controller: cards,
                  itemCount: restaurants.length,
                  onPageChanged: onCardChanged,
                  itemBuilder: (context, i) => AnimatedBuilder(
                    animation: cards,
                    builder: (context, child) {
                      final page =
                          cards.hasClients && cards.position.haveDimensions
                          ? cards.page ?? selected.toDouble()
                          : selected.toDouble();
                      final t = (page - i).abs().clamp(0.0, 1.0);
                      return Transform.scale(
                        scale: 1 - t * .06,
                        alignment: Alignment.topCenter,
                        child: Opacity(opacity: 1 - t * .35, child: child),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: LayoutBuilder(
                        builder: (context, box) => RestaurantPhotoCard(
                          restaurant: restaurants[i],
                          available: inventory[restaurants[i].id]!,
                          width: box.maxWidth,
                          photoHeight: 118,
                          onTap: () => onOpen(restaurants[i]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsetsDirectional.fromSTEB(22, 4, 22, 0),
                child: Text(
                  '© OpenStreetMap contributors',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 10, color: AppColors.faint),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 4),
                child: Text(
                  s.nearbyLabel,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final (i, r) in restaurants.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: RestaurantCard(
                    restaurant: r,
                    available: inventory[r.id]!,
                    divider: i < restaurants.length - 1,
                    onTap: () => onOpen(r),
                  ),
                ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
            ],
          ],
        ),
      ),
    );
  }
}

/// The map layer: graphite tiles and one photo pin per restaurant.
class RestaurantMap extends StatelessWidget {
  const RestaurantMap({
    super.key,
    required this.controller,
    required this.restaurants,
    required this.inventory,
    required this.selected,
    required this.initialFit,
    required this.onPin,
    required this.onTilesFailed,
  });
  final MapController controller;
  final List<Restaurant> restaurants;
  final Map<int, int> inventory;
  final int selected;
  final CameraFit? initialFit;
  final ValueChanged<int> onPin;
  final VoidCallback onTilesFailed;

  @override
  Widget build(BuildContext context) {
    // Draw the selected pin last so it sits above its neighbours.
    final order = [
      for (var i = 0; i < restaurants.length; i++)
        if (i != selected) i,
      if (restaurants.isNotEmpty) selected,
    ];
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: const LatLng(31.958, 35.905),
        initialZoom: 13,
        initialCameraFit: initialFit,
        // Low enough to fit branches in different countries on one screen.
        minZoom: 3,
        maxZoom: 18,
        backgroundColor: AppColors.mist,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: 'app.ezwitti.demo',
          tileBuilder: (context, tile, _) =>
              ColorFiltered(colorFilter: _paperTiles, child: tile),
          errorTileCallback: (_, _, _) => onTilesFailed(),
        ),
        MarkerLayer(
          markers: [
            for (final i in order)
              Marker(
                key: ValueKey(restaurants[i].id),
                point: LatLng(
                  restaurants[i].latitude,
                  restaurants[i].longitude,
                ),
                width: 190,
                height: 200,
                alignment: Alignment.topCenter,
                child: _PhotoPin(
                  restaurant: restaurants[i],
                  available: inventory[restaurants[i].id]!,
                  selected: i == selected,
                  onTap: () => onPin(i),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A teardrop map marker holding the restaurant's photograph, with a
/// coloured stock badge and a soft ground shadow. The selected marker grows,
/// turns ink, shows a name card, and sends two olive pulses across the
/// ground.
class _PhotoPin extends StatefulWidget {
  const _PhotoPin({
    required this.restaurant,
    required this.available,
    required this.selected,
    required this.onTap,
  });
  final Restaurant restaurant;
  final int available;
  final bool selected;
  final VoidCallback onTap;
  @override
  State<_PhotoPin> createState() => _PhotoPinState();
}

class _PhotoPinState extends State<_PhotoPin>
    with SingleTickerProviderStateMixin {
  // Two pulses, one after the other, then rest.
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.selected && _pulse.status == AnimationStatus.dismissed) {
      _startPulse();
    }
  }

  @override
  void didUpdateWidget(covariant _PhotoPin oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _startPulse();
  }

  void _startPulse() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.restaurant;
    final selected = widget.selected;
    final (status, statusColor) = restaurantStatus(
      context,
      r,
      widget.available,
    );
    final duration = AppMotion.of(context, AppMotion.base);
    final badgeColor = statusColor == AppColors.faint
        ? AppColors.faint
        : statusColor;
    final ring = selected
        ? AppColors.ink
        : r.original
        ? AppColors.clay
        : AppColors.paper;
    Widget photo = Image.asset(
      r.image,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    if (!r.open) photo = ColorFiltered(colorFilter: greyscale, child: photo);
    const pinWidth = 54.0;
    const pinHeight = pinWidth * 1.3;
    return Semantics(
      button: true,
      selected: selected,
      label: '${r.name(language(context))}, $status',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // The name card is information only; taps reach any pin beneath it.
          IgnorePointer(
            child: AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween(begin: .85, end: 1.0).animate(animation),
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              ),
              child: selected
                  ? _NameCard(
                      key: const ValueKey('card'),
                      name: r.name(language(context)),
                      price: money(context, r.price, r.currency),
                      status: status,
                      statusColor: badgeColor,
                    )
                  : const SizedBox(key: ValueKey('none'), height: 0),
            ),
          ),
          GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Ground: a soft shadow, plus the olive pulse when selected.
                Positioned(
                  bottom: -7,
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) => CustomPaint(
                      size: const Size(90, 30),
                      painter: _GroundPainter(
                        pulse: _pulse.isAnimating ? _pulse.value : null,
                      ),
                    ),
                  ),
                ),
                // Layout reserves the enlarged size so the whole selected
                // pin, badge included, stays tappable.
                SizedBox(
                  width: (pinWidth + 16) * 1.24,
                  height: (pinHeight + 10) * 1.24,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedScale(
                      scale: selected ? 1.22 : 1,
                      alignment: Alignment.bottomCenter,
                      duration: duration,
                      curve: AppMotion.settle,
                      child: SizedBox(
                        width: pinWidth + 16,
                        height: pinHeight + 10,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned(
                              bottom: 0,
                              child: CustomPaint(
                                size: const Size(pinWidth, pinHeight),
                                painter: _TeardropPainter(ring),
                                child: SizedBox(
                                  width: pinWidth,
                                  height: pinHeight,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: ClipOval(
                                        child: SizedBox.square(
                                          dimension: pinWidth - 8,
                                          child: photo,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              top: 0,
                              end: 0,
                              child: AnimatedContainer(
                                duration: duration,
                                constraints: const BoxConstraints(minWidth: 24),
                                height: 24,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.paper,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  number(context, widget.available),
                                  style: const TextStyle(
                                    color: AppColors.paper,
                                    fontSize: 11.5,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  const _NameCard({
    super.key,
    required this.name,
    required this.price,
    required this.status,
    required this.statusColor,
  });
  final String name, price, status;
  final Color statusColor;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
    constraints: const BoxConstraints(maxWidth: 180),
    decoration: BoxDecoration(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(AppRadii.medium),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.paper,
            fontSize: 13.5,
            height: 1.25,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              price,
              style: const TextStyle(
                color: Color(0xFFCFCFCA),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: statusColor == AppColors.olive
                    ? AppColors.oliveLight
                    : statusColor == AppColors.clay
                    ? AppColors.clayLight
                    : AppColors.faint,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// A classic map marker: a circle that narrows to a point at the bottom.
class _TeardropPainter extends CustomPainter {
  _TeardropPainter(this.fill);
  final Color fill;

  static Path shape(Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final tip = Offset(r, size.height);
    final d = tip.dy - center.dy;
    final phi = math.acos((r / d).clamp(-1.0, 1.0));
    final left = center + Offset(-math.sin(phi), math.cos(phi)) * r;
    return Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: r),
        math.pi / 2 + phi,
        2 * math.pi - 2 * phi,
        false,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape(size);
    canvas
      ..drawShadow(path, const Color(0x66000000), 4, false)
      ..drawPath(path, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_TeardropPainter oldDelegate) => oldDelegate.fill != fill;
}

/// A soft ellipse under the pin tip; while [pulse] runs, two olive rings
/// spread from it and fade.
class _GroundPainter extends CustomPainter {
  _GroundPainter({this.pulse});
  final double? pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 22, height: 7),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    final value = pulse;
    if (value == null) return;
    for (final offset in const [0.0, .5]) {
      final t = ((value - offset) / .5).clamp(0.0, 1.0);
      if (t == 0 || t == 1) continue;
      final eased = Curves.easeOutCubic.transform(t);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: 16 + 74 * eased,
          height: 6 + 24 * eased,
        ),
        Paint()
          ..color = AppColors.olive.withValues(alpha: .55 * (1 - t))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_GroundPainter oldDelegate) => oldDelegate.pulse != pulse;
}
