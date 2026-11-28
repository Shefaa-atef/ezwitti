// AI-assisted change: Each code is a black ticket stub with a QR and its typeable short code, a perforation and a draining validity bar. Live mode waits for the other side to scan and then opens the receipt; on-device mode keeps a demo button. The receipt draws a check-mark and bursts into sparkles for sponsorships.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:qr_flutter/qr_flutter.dart';
import '../../../app/backend/app_backend.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import 'code_entry.dart' show spacedShortCode;

/// Matches the five-minute validity issued by the view model.
const _codeLifetimeSeconds = 300;

class MealCodePage extends ConsumerStatefulWidget {
  const MealCodePage({super.key, required this.code, this.embedded = false});
  final MealCode code;
  final bool embedded;
  @override
  ConsumerState<MealCodePage> createState() => _MealCodePageState();
}

class _MealCodePageState extends ConsumerState<MealCodePage> {
  late MealCode code;
  Timer? ticker;
  Timer? poller;
  var _checking = false;
  var _busy = false;
  var _done = false;

  @override
  void initState() {
    super.initState();
    code = widget.code;
    _startTimers();
  }

  void _startTimers() {
    ticker?.cancel();
    // Expiry is validated by the view model clock, not by this visual countdown.
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    poller?.cancel();
    // Live mode: the other side scans on their own phone, so check the code
    // until it is used, then open the receipt here too.
    if (ref.read(appBackendProvider).live) {
      poller = Timer.periodic(const Duration(seconds: 4), (_) => _checkUsed());
    }
  }

  Future<void> _checkUsed() async {
    if (_checking || _done) return;
    final vm = ref.read(mealFlowProvider.notifier);
    if (vm.secondsLeft(code) == 0) return;
    _checking = true;
    try {
      final event = await ref.read(appBackendProvider).checkUsed(code);
      if (event != null && mounted && !_done) _showReceipt(event);
    } catch (_) {
      // A missed check is retried on the next tick.
    } finally {
      _checking = false;
    }
  }

  @override
  void didUpdateWidget(covariant MealCodePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code.id != widget.code.id) {
      code = widget.code;
      _startTimers();
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    poller?.cancel();
    super.dispose();
  }

  Future<void> _primaryAction(bool guest, bool expired) async {
    if (_busy) return;
    final backend = ref.read(appBackendProvider);
    setState(() => _busy = true);
    try {
      if (expired) {
        final renewed = guest
            ? await backend.issueGuestCode(code.restaurantId, code.mealId!)
            : await backend.confirmSponsorship(
                code.restaurantId,
                code.quantity,
              );
        if (!mounted) return;
        HapticFeedback.mediumImpact();
        setState(() => code = renewed);
        _startTimers();
        return;
      }
      // On-device demo only: stands in for the other person's scan.
      final event = guest
          ? await backend.redeemGuestCode(code.shortCode, code.restaurantId)
          : await backend.completeSponsorship(
              code.shortCode,
              code.restaurantId,
            );
      if (mounted) _showReceipt(event);
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showReceipt(MealEvent event) {
    _done = true;
    poller?.cancel();
    final route = MaterialPageRoute<void>(
      builder: (_) => MealReceiptPage(event: event),
    );
    if (widget.embedded) {
      Navigator.push(context, route);
    } else {
      Navigator.pushReplacement(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(mealFlowProvider.notifier);
    final live = ref.watch(appBackendProvider).live;
    final s = l10n(context);
    final r = vm.restaurant(code.restaurantId);
    final guest = code.purpose == CodePurpose.redemption;
    final remaining = vm.secondsLeft(code);
    final expired = remaining == 0;
    final title = guest ? s.codeTitle : s.activateSponsorCode;
    final meal = r.meals.where((m) => m.id == code.mealId).firstOrNull;
    final content = ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        const SizedBox(height: 6),
        _Ticket(
          restaurant: r.name(language(context)),
          detail: guest
              ? meal?.name(language(context)) ?? ''
              : '${s.quantityLabel}: ${number(context, code.quantity)}',
          shortCode: code.shortCode,
          codeLabel: s.codeLabel,
          payload: code.payload,
          semanticsLabel: title,
          remaining: remaining,
          expiredLabel: s.codeExpired,
          remainingLabel: s.expiresLabel,
        ),
        const SizedBox(height: 22),
        Text(
          guest ? s.qrInstructions : s.sponsorQrInstructions,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        if (live && !expired)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                s.waitingForScan,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          )
        else
          FilledButton(
            onPressed: _busy ? null : () => _primaryAction(guest, expired),
            child: Text(
              expired
                  ? s.renewCode
                  : guest
                  ? s.simulateRedemption
                  : s.simulateSponsorScan,
            ),
          ),
      ],
    );
    return widget.embedded
        ? content
        : Scaffold(
            appBar: AppBar(title: Text(title)),
            body: content,
          );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.restaurant,
    required this.detail,
    required this.shortCode,
    required this.codeLabel,
    required this.payload,
    required this.semanticsLabel,
    required this.remaining,
    required this.expiredLabel,
    required this.remainingLabel,
  });
  final String restaurant, detail, shortCode, codeLabel, payload;
  final String semanticsLabel;
  final String expiredLabel, remainingLabel;
  final int remaining;

  static const _headerHeight = 128.0;

  @override
  Widget build(BuildContext context) {
    final expired = remaining == 0;
    final clock =
        '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: ClipPath(
          clipper: const _TicketClipper(notchY: _headerHeight),
          child: ColoredBox(
            color: AppColors.ink,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _headerHeight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const BrandLogo(width: 58, color: AppColors.paper),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          restaurant,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.paper,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFFCFCFCA)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 1,
                  child: CustomPaint(painter: _PerforationPainter()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  child: Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, box) {
                          final size = math.min(220.0, box.maxWidth - 28);
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.paper,
                              borderRadius: BorderRadius.circular(
                                AppRadii.large - 6,
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: AppMotion.of(context, AppMotion.base),
                              child: expired
                                  ? SizedBox.square(
                                      key: const ValueKey('expired'),
                                      dimension: size,
                                      child: const Icon(
                                        Icons.timer_off_outlined,
                                        size: 64,
                                        color: AppColors.faint,
                                      ),
                                    )
                                  : Column(
                                      key: ValueKey(payload),
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        QrImageView(
                                          data: payload,
                                          size: size,
                                          padding: EdgeInsets.zero,
                                          eyeStyle: const QrEyeStyle(
                                            eyeShape: QrEyeShape.square,
                                            color: AppColors.ink,
                                          ),
                                          dataModuleStyle:
                                              const QrDataModuleStyle(
                                                dataModuleShape:
                                                    QrDataModuleShape.square,
                                                color: AppColors.ink,
                                              ),
                                          semanticsLabel: semanticsLabel,
                                        ),
                                        const SizedBox(height: 12),
                                        // The typeable alternative to the QR.
                                        Semantics(
                                          label: '$codeLabel $shortCode',
                                          excludeSemantics: true,
                                          child: Text(
                                            spacedShortCode(shortCode),
                                            textDirection: TextDirection.ltr,
                                            style: const TextStyle(
                                              fontSize: 26,
                                              height: 1.1,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 5,
                                              fontFeatures: [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              expired ? expiredLabel : remainingLabel,
                              style: TextStyle(
                                color: expired
                                    ? AppColors.sage
                                    : const Color(0xFFA9A9A3),
                              ),
                            ),
                          ),
                          if (!expired)
                            Text(
                              clock,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: AppColors.paper,
                                fontSize: 30,
                                height: 1,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: SizedBox(
                          height: 3,
                          child: ColoredBox(
                            color: const Color(0x33FFFFFF),
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: remaining / _codeLifetimeSeconds,
                              child: ColoredBox(
                                color: remaining < 60
                                    ? AppColors.clayLight
                                    : AppColors.oliveLight,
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
          ),
        ),
      ),
    );
  }
}

/// A rounded ticket with two semicircular notches where the stub tears off.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.notchY});
  final double notchY;
  @override
  Path getClip(Size size) {
    const notch = 12.0;
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppRadii.large),
        ),
      );
    final cuts = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, notchY), radius: notch))
      ..addOval(
        Rect.fromCircle(center: Offset(size.width, notchY), radius: notch),
      );
    return Path.combine(PathOperation.difference, body, cuts);
  }

  @override
  bool shouldReclip(_TicketClipper oldClipper) => oldClipper.notchY != notchY;
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x55FFFFFF)
      ..strokeWidth = 1.2;
    const dash = 6.0, gap = 5.0;
    for (var x = 20.0; x < size.width - 20; x += dash + gap) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter oldDelegate) => false;
}

class MealReceiptPage extends ConsumerWidget {
  const MealReceiptPage({super.key, required this.event});
  final MealEvent event;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final r = ref.watch(restaurantRepositoryProvider).find(event.restaurantId);
    final guest = event.purpose == CodePurpose.redemption;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 320,
              height: guest ? 96 : 190,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // A sponsorship is a celebration: sparkles burst from the check.
                  if (!guest) const Positioned.fill(child: _SparkleBurst()),
                  const _DrawnCheck(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            guest ? s.successRedemption : s.successSponsorship,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            [
              r.name(language(context)),
              if (guest)
                r.meals
                    .firstWhere((m) => m.id == event.mealId)
                    .name(language(context)),
            ].join(' · '),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            DateFormat.yMMMd(language(context)).add_jm().format(event.date),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          FactRow(
            label: s.quantityLabel,
            value: number(context, event.quantity),
          ),
          if (!guest)
            FactRow(
              label: s.totalLabel,
              value: money(context, event.quantity * r.price, r.currency),
              emphasis: true,
            ),
          if (guest)
            FactRow(
              label: s.mealsLeftLabel,
              value: number(context, ref.watch(mealFlowProvider).allowance),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          child: Text(s.common_done),
        ),
      ),
    );
  }
}

/// An ink disc that grows in, then a check-mark drawn stroke by stroke.
class _DrawnCheck extends StatefulWidget {
  const _DrawnCheck();
  @override
  State<_DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<_DrawnCheck>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 820),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.status == AnimationStatus.dismissed) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        HapticFeedback.heavyImpact();
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 88,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) =>
            CustomPaint(painter: _CheckPainter(_controller.value)),
      ),
    ),
  );
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final disc = Curves.easeOutBack.transform((t / .45).clamp(0.0, 1.0));
    canvas.drawCircle(
      center,
      size.width / 2 * disc,
      Paint()..color = AppColors.olive,
    );
    final draw = Curves.easeOutCubic.transform(
      ((t - .35) / .65).clamp(0.0, 1.0),
    );
    if (draw == 0) return;
    final w = size.width;
    final path = Path()
      ..moveTo(w * .3, w * .52)
      ..lineTo(w * .44, w * .65)
      ..lineTo(w * .71, w * .37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * draw),
      Paint()
        ..color = AppColors.paper
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) => oldDelegate.t != t;
}

/// A one-shot burst of coloured confetti and four-point sparkles from the
/// centre, used when a sponsorship is recorded. Skipped with reduced motion.
class _SparkleBurst extends StatefulWidget {
  const _SparkleBurst();
  @override
  State<_SparkleBurst> createState() => _SparkleBurstState();
}

class _SparkleBurstState extends State<_SparkleBurst>
    with SingleTickerProviderStateMixin {
  // Created only when the burst plays, so reduced motion leaves nothing to
  // dispose.
  AnimationController? _controller;
  late final List<_Particle> _particles = _Particle.burst(34);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller == null && !MediaQuery.disableAnimationsOf(context)) {
      _controller = AnimationController(
        vsync: this,
        // The first 260 ms wait for the check disc to pop.
        duration: const Duration(milliseconds: 1960),
      )..forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return controller == null
        ? const SizedBox.shrink()
        : IgnorePointer(
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) => CustomPaint(
                  painter: _SparklePainter(
                    _particles,
                    ((controller.value - .13) / .87).clamp(0.0, 1.0),
                  ),
                ),
              ),
            ),
          );
  }
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.spin,
    required this.color,
    required this.kind,
    required this.delay,
  });
  final double angle, distance, size, spin, delay;
  final Color color;

  /// 0: four-point sparkle, 1: confetti strip, 2: dot.
  final int kind;

  static const _palette = [
    AppColors.olive,
    AppColors.oliveLight,
    AppColors.clay,
    AppColors.clayLight,
    AppColors.sage,
    AppColors.ink,
  ];

  static List<_Particle> burst(int count) {
    final random = math.Random(7);
    return [
      for (var i = 0; i < count; i++)
        _Particle(
          angle: (i / count) * math.pi * 2 + random.nextDouble() * .35,
          distance: 70 + random.nextDouble() * 80,
          size: 4 + random.nextDouble() * 6,
          spin: (random.nextDouble() - .5) * 8,
          color: _palette[i % _palette.length],
          kind: i % 3,
          delay: random.nextDouble() * .18,
        ),
    ];
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.particles, this.t);
  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    final center = size.center(Offset.zero);
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final travel = Curves.easeOutCubic.transform(local);
      final fall = 26 * local * local;
      final position =
          center +
          Offset(math.cos(p.angle), math.sin(p.angle)) * (p.distance * travel) +
          Offset(0, fall);
      final opacity = local < .65 ? 1.0 : 1 - (local - .65) / .35;
      final scale = local < .15 ? local / .15 : 1.0;
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(p.spin * local)
        ..scale(scale);
      switch (p.kind) {
        case 0:
          final r = p.size * 1.3;
          final w = r * .28;
          canvas.drawPath(
            Path()
              ..moveTo(0, -r)
              ..quadraticBezierTo(w, -w, r, 0)
              ..quadraticBezierTo(w, w, 0, r)
              ..quadraticBezierTo(-w, w, -r, 0)
              ..quadraticBezierTo(-w, -w, 0, -r)
              ..close(),
            paint,
          );
        case 1:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.size * .7,
                height: p.size * 1.8,
              ),
              const Radius.circular(1.5),
            ),
            paint,
          );
        default:
          canvas.drawCircle(Offset.zero, p.size * .45, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.t != t;
}
