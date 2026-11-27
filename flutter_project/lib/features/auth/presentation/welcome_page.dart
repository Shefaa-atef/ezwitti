// AI-assisted change: Onboarding with the four supplied illustrations over tinted discs, a black text panel with progress in each step's colour, gesture-driven parallax, and a draggable role sheet whose cards carry a coloured role badge and fill with that colour while pressed.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand_assets.dart';
import '../../../di/locator.dart';
import '../../../l10n/language_vm/language_providers.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../domain/models/app_role.dart';
import 'auth_page.dart';

Future<void>? _previewSetup;

@Preview(name: 'Onboarding', size: Size(390, 780))
Widget onboardingPreview() => FutureBuilder<void>(
  future: _previewSetup ??= setupLocator(),
  builder: (context, snapshot) {
    if (snapshot.hasError) throw snapshot.error!;
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    return const ProviderScope(child: App());
  },
);

const _onInk = AppColors.paper;
const _onInkMuted = Color(0xFFB9B9B3);

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with SingleTickerProviderStateMixin {
  static const _images = BrandPhotos.onboarding;
  final _pages = PageController();
  final _sheetKey = GlobalKey();
  late final _sheet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
    reverseDuration: const Duration(milliseconds: 340),
  );
  Drag? _textDrag;
  int _step = 0;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);
  bool get _sheetOpen => _sheet.value > 0;
  double get _page => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page ?? _step.toDouble()
      : _step.toDouble();

  @override
  void initState() {
    super.initState();
    _sheet.addStatusListener((_) => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final image in [
      ..._images,
      BrandPhotos.sponsor,
      BrandPhotos.guest,
      BrandPhotos.restaurant,
    ]) {
      precacheImage(AssetImage(image), context);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _sheet.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    if (_reduceMotion) {
      _pages.jumpToPage(step);
    } else {
      _pages.animateToPage(
        step,
        duration: AppMotion.slow,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _advance() {
    HapticFeedback.selectionClick();
    if (_step == _images.length - 1) {
      _openSheet();
    } else {
      _goTo(_step + 1);
    }
  }

  void _openSheet() {
    HapticFeedback.lightImpact();
    if (_reduceMotion) {
      _sheet.value = 1;
    } else {
      _sheet.animateTo(1, curve: Curves.easeOutCubic);
    }
  }

  void _closeSheet() {
    if (_reduceMotion) {
      _sheet.value = 0;
      return;
    }
    _sheet.animateBack(0, curve: Curves.easeInCubic);
  }

  double get _sheetHeight =>
      (_sheetKey.currentContext?.size?.height ?? 480).clamp(1, double.infinity);

  void _dragSheet(DragUpdateDetails details) {
    _sheet.value -= details.primaryDelta! / _sheetHeight;
  }

  void _releaseSheet(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 500 || (_sheet.value < .62 && velocity >= 0)) {
      _closeSheet();
    } else {
      _sheet.animateTo(1, curve: Curves.easeOutCubic);
    }
  }

  // The text panel sits outside the PageView; forward its swipes so the
  // whole screen turns the page.
  void _startTextDrag(DragStartDetails details) =>
      _textDrag = _pages.position.drag(details, () => _textDrag = null);

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final titles = [
      s.welcomeHeading,
      s.onboardSponsorTitle,
      s.discoverHeading,
      s.onboardRestaurantTitle,
    ];
    final descriptions = [
      s.welcomeMessage,
      s.onboardSponsorMessage,
      s.discoverMessage,
      s.onboardRestaurantMessage,
    ];
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final media = MediaQuery.of(context);

    return PopScope(
      canPop: !_sheetOpen && _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_sheetOpen) {
          _closeSheet();
        } else if (_step > 0) {
          _goTo(_step - 1);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Scaffold(
            backgroundColor: AppColors.paper,
            body: LayoutBuilder(
              builder: (context, viewport) {
                final wide = viewport.maxWidth >= 820;
                final compact = viewport.maxHeight < 700;
                final art = _IllustrationPager(
                  controller: _pages,
                  images: _images,
                  step: _step,
                  topInset: wide ? 72 : media.padding.top + 60,
                  onPageChanged: (index) {
                    HapticFeedback.selectionClick();
                    setState(() => _step = index);
                  },
                );
                final text = AnimatedBuilder(
                  animation: _pages,
                  builder: (context, _) => _TourText(
                    page: _page,
                    step: _step,
                    titles: titles,
                    descriptions: descriptions,
                    titleSize: wide ? 44 : (compact ? 27 : 32),
                    lineHeight: arabic ? 1.25 : 1.1,
                    actions: _TourActions(
                      step: _step,
                      last: _images.length - 1,
                      onBack: () => _goTo(_step - 1),
                      onNext: _advance,
                    ),
                  ),
                );
                final panel = GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  dragStartBehavior: DragStartBehavior.down,
                  onHorizontalDragStart: _startTextDrag,
                  onHorizontalDragUpdate: (d) => _textDrag?.update(d),
                  onHorizontalDragEnd: (d) => _textDrag?.end(d),
                  onHorizontalDragCancel: () => _textDrag?.cancel(),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: wide
                          ? BorderRadius.zero
                          : const BorderRadius.vertical(
                              top: Radius.circular(AppRadii.large + 6),
                            ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        26,
                        wide ? 0 : 26,
                        26,
                        wide ? 0 : media.padding.bottom + 18,
                      ),
                      child: wide ? Center(child: text) : text,
                    ),
                  ),
                );
                final layout = wide
                    ? Row(
                        children: [
                          Expanded(child: art),
                          SizedBox(width: 480, child: panel),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(child: art),
                          panel,
                        ],
                      );
                return Stack(
                  children: [
                    Positioned.fill(child: layout),
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      end: wide ? 480 : 0,
                      child: SafeArea(
                        bottom: false,
                        child: _TopBar(
                          sheetOpen: _sheetOpen,
                          onSkip: _openSheet,
                          onLanguage: (value) => ref
                              .read(languageVmProvider)
                              .changeLanguage(value),
                        ),
                      ),
                    ),
                    if (_sheetOpen || _sheet.isAnimating)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _sheet,
                          builder: (context, child) => _InvitationSheet(
                            sheetKey: _sheetKey,
                            progress: _sheet.value,
                            maxWidth: wide ? 520 : double.infinity,
                            onClose: _closeSheet,
                            onDragUpdate: _dragSheet,
                            onDragEnd: _releaseSheet,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.sheetOpen,
    required this.onSkip,
    required this.onLanguage,
  });
  final bool sheetOpen;
  final VoidCallback onSkip;
  final ValueChanged<String> onLanguage;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 0),
      child: Row(
        children: [
          const SizedBox(width: 88, height: 46, child: BrandLogo()),
          const Spacer(),
          PopupMenuButton<String>(
            tooltip: s.languageLabel,
            icon: const Icon(Icons.language),
            onSelected: onLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ar', child: Text('العربية')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          if (!sheetOpen)
            TextButton(onPressed: onSkip, child: Text(s.skipLabel)),
        ],
      ),
    );
  }
}

/// Swipeable illustrations. Each drawing lags behind the swipe, shrinks and
/// fades slightly as it leaves, and settles from a small lift when it
/// becomes the current page.
class _IllustrationPager extends StatelessWidget {
  const _IllustrationPager({
    required this.controller,
    required this.images,
    required this.step,
    required this.topInset,
    required this.onPageChanged,
  });
  final PageController controller;
  final List<String> images;
  final int step;
  final double topInset;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final settle = AppMotion.of(context, const Duration(milliseconds: 900));
    return PageView.builder(
      controller: controller,
      itemCount: images.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) => LayoutBuilder(
        builder: (context, box) {
          final stage = (box.maxHeight - topInset - 8).clamp(
            0.0,
            double.infinity,
          );
          final disc = (stage < box.maxWidth ? stage : box.maxWidth) * .86;
          final direction = rtl ? -1.0 : 1.0;
          return Padding(
            padding: EdgeInsets.only(top: topInset, bottom: 8),
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, art) {
                final page =
                    controller.hasClients && controller.position.haveDimensions
                    ? controller.page ?? step.toDouble()
                    : step.toDouble();
                final t = (page - index).clamp(-1.0, 1.0);
                // Two depths: the disc drifts a little, the drawing more.
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.translate(
                      offset: Offset(t * box.maxWidth * .2 * direction, 0),
                      child: Container(
                        width: disc,
                        height: disc,
                        decoration: BoxDecoration(
                          color: BrandPhotos.onboardingTints[index],
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: (1 - t.abs() * .7).clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(t * box.maxWidth * .5 * direction, 0),
                        child: Transform.scale(
                          scale: 1 - t.abs() * .12,
                          child: art,
                        ),
                      ),
                    ),
                  ],
                );
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: index == step ? 0.0 : 1.0),
                duration: settle,
                curve: Curves.easeOutBack,
                builder: (context, lift, child) => Transform.translate(
                  offset: Offset(0, 14 * lift),
                  child: child,
                ),
                // The drawings carry generous transparent margins.
                child: SizedBox.square(
                  dimension: disc * 1.12,
                  child: Image.asset(
                    images[index],
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Headline, description and progress that follow the finger during a swipe.
class _TourText extends StatelessWidget {
  const _TourText({
    required this.page,
    required this.step,
    required this.titles,
    required this.descriptions,
    required this.titleSize,
    required this.lineHeight,
    required this.actions,
  });
  final double page;
  final int step;
  final List<String> titles, descriptions;
  final double titleSize, lineHeight;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget layer(int i, Widget child) {
      final t = page - i;
      final visible = t.abs() < .5;
      return IgnorePointer(
        ignoring: !visible,
        child: ExcludeSemantics(
          excluding: i != step,
          child: Opacity(
            opacity: (1 - t.abs() * 1.8).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(-t * 56 * (rtl ? -1 : 1), 0),
              child: child,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < titles.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 3,
                      child: ColoredBox(
                        color: const Color(0x33FFFFFF),
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: (page - i + 1).clamp(0.0, 1.0),
                          child: ColoredBox(
                            color: BrandPhotos.onboardingAccents[i],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Headlines differ in length; anchoring them to the bottom keeps the
        // current one sitting directly on its description.
        Stack(
          alignment: AlignmentDirectional.bottomStart,
          children: [
            for (var i = 0; i < titles.length; i++)
              layer(
                i,
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    titles[i],
                    style: TextStyle(
                      color: _onInk,
                      fontSize: titleSize,
                      height: lineHeight,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Stack(
          children: [
            for (var i = 0; i < descriptions.length; i++)
              layer(
                i,
                Text(
                  descriptions[i],
                  style: const TextStyle(
                    color: _onInkMuted,
                    fontSize: 15.5,
                    height: 1.55,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        actions,
      ],
    );
  }
}

class _TourActions extends StatelessWidget {
  const _TourActions({
    required this.step,
    required this.last,
    required this.onBack,
    required this.onNext,
  });
  final int step, last;
  final VoidCallback onBack, onNext;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final duration = AppMotion.of(context, AppMotion.base);
    return Row(
      children: [
        MotionSize(
          duration: duration,
          child: step == 0
              ? const SizedBox(height: 56)
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: IconButton.outlined(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: onBack,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(56, 56),
                      foregroundColor: _onInk,
                      side: const BorderSide(color: Color(0x66FFFFFF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.medium),
                      ),
                    ),
                    icon: const BackButtonIcon(),
                  ),
                ),
        ),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _onInk,
              foregroundColor: AppColors.ink,
              minimumSize: const Size(0, 56),
            ),
            onPressed: onNext,
            child: AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .35),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Text(
                step < last ? s.nextLabel : s.startLabel,
                key: ValueKey(step < last),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The role picker, presented like an invitation card drawn up from the
/// bottom of the screen. Drag it down or tap outside to put it back.
class _InvitationSheet extends StatelessWidget {
  const _InvitationSheet({
    required this.sheetKey,
    required this.progress,
    required this.maxWidth,
    required this.onClose,
    required this.onDragUpdate,
    required this.onDragEnd,
  });
  final Key sheetKey;
  final double progress, maxWidth;
  final VoidCallback onClose;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: ColoredBox(
              color: Colors.black.withValues(alpha: .6 * progress),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: MediaQuery.sizeOf(context).height * .92,
            ),
            child: FractionalTranslation(
              translation: Offset(0, 1 - progress),
              child: GestureDetector(
                onVerticalDragUpdate: onDragUpdate,
                onVerticalDragEnd: onDragEnd,
                child: Material(
                  key: sheetKey,
                  color: AppColors.paper,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadii.large + 6),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 10, 20, bottom + 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.line,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 4,
                                ),
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    s.chooseRole,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).closeButtonTooltip,
                              onPressed: onClose,
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final (i, role) in AppRole.values.indexed)
                          _Staggered(
                            progress: progress,
                            index: i,
                            child: _RoleRow(role: role),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Rows rise one after another while the sheet opens.
class _Staggered extends StatelessWidget {
  const _Staggered({
    required this.progress,
    required this.index,
    required this.child,
  });
  final double progress;
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final start = .25 + index * .12;
    final t = Curves.easeOutCubic.transform(
      ((progress - start) / (1 - start)).clamp(0.0, 1.0),
    );
    return Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
    );
  }
}

class _RoleRow extends ConsumerStatefulWidget {
  const _RoleRow({required this.role});
  final AppRole role;
  @override
  ConsumerState<_RoleRow> createState() => _RoleRowState();
}

class _RoleRowState extends ConsumerState<_RoleRow> {
  var active = false;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final (hint, icon) = switch (widget.role) {
      AppRole.sponsor => (s.roleSponsorHint, Icons.favorite_outline),
      AppRole.guest => (s.roleGuestHint, Icons.restaurant_outlined),
      AppRole.restaurant => (s.roleRestaurantHint, Icons.storefront_outlined),
    };
    final duration = AppMotion.of(context, AppMotion.quick);
    final palette = RolePalette.of(widget.role);

    final fg = active ? AppColors.paper : AppColors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: active ? palette.accent : AppColors.mist,
          borderRadius: BorderRadius.circular(AppRadii.large),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.large),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onHighlightChanged: (value) => setState(() => active = value),
            onHover: (value) => setState(() => active = value),
            onFocusChange: (value) => setState(() => active = value),
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AuthPage(role: widget.role)),
              );
            },
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 18, 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: Stack(
                      children: [
                        RoleAvatar(
                          role: widget.role,
                          size: 76,
                          background: AppColors.paper,
                        ),
                        PositionedDirectional(
                          bottom: 0,
                          end: 0,
                          child: AnimatedContainer(
                            duration: duration,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: active ? AppColors.paper : palette.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: active ? palette.accent : AppColors.mist,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              icon,
                              size: 14,
                              color: active ? palette.accent : AppColors.paper,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: duration,
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 23,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: fg,
                          ),
                          child: Text(roleName(context, widget.role)),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: duration,
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 14,
                            height: 1.4,
                            color: active
                                ? const Color(0xE6FFFFFF)
                                : AppColors.muted,
                          ),
                          child: Text(hint),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward, size: 20, color: fg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
