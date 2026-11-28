// AI-assisted change: Scanning and its typed alternative: a camera-style viewfinder with an olive sweep, a six-character code field, an inline entry block and a bottom sheet, used by restaurants and sponsors.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/vm/meal_flow_vm.dart' show normalizeShortCode;

/// Formats a short code for reading: `ABC123` becomes `ABC 123`.
String spacedShortCode(String code) =>
    code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;

/// Upper-cases letters as they are typed.
class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

/// A title, hint, code field and confirm button. [onSubmit] receives the
/// normalised code and returns true when it was accepted, which clears the
/// field.
class ManualCodeEntry extends StatefulWidget {
  const ManualCodeEntry({
    super.key,
    required this.onSubmit,
    this.autofocus = false,
  });
  final Future<bool> Function(String code) onSubmit;
  final bool autofocus;
  @override
  State<ManualCodeEntry> createState() => _ManualCodeEntryState();
}

class _ManualCodeEntryState extends State<ManualCodeEntry> {
  final _code = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  bool get _complete => normalizeShortCode(_code.text).length == 6;

  Future<void> _submit() async {
    if (!_complete || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      if (await widget.onSubmit(normalizeShortCode(_code.text))) _code.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.enterCodeTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(s.enterCodeHint, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 14),
        TextField(
          controller: _code,
          autofocus: widget.autofocus,
          autocorrect: false,
          enableSuggestions: false,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          keyboardType: TextInputType.visiblePassword,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 -]')),
            LengthLimitingTextInputFormatter(8),
            _UpperCase(),
          ],
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: 8,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            labelText: s.codeLabel,
            hintText: 'ABC 123',
            hintStyle: const TextStyle(
              color: Color(0xFFC4C4BF),
              letterSpacing: 8,
            ),
            floatingLabelAlignment: FloatingLabelAlignment.center,
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.paper,
                  ),
                )
              : const Icon(Icons.keyboard_outlined),
          onPressed: _complete && !_busy ? _submit : null,
          label: Text(s.submitCode),
        ),
      ],
    );
  }
}

/// Opens [ManualCodeEntry] in a sheet above the keyboard and returns the
/// typed code once confirmed, or null if dismissed. Callers validate and
/// navigate after the sheet has closed.
Future<String?> showCodeEntrySheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.large + 6),
        ),
      ),
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          20,
          22,
          MediaQuery.viewInsetsOf(sheet).bottom +
              MediaQuery.paddingOf(sheet).bottom +
              20,
        ),
        child: ManualCodeEntry(
          autofocus: true,
          onSubmit: (code) {
            Navigator.pop(sheet, code);
            return Future.value(true);
          },
        ),
      ),
    );

/// A camera-style frame: four corner brackets and a slow sweep line. This is
/// a visual stand-in until camera scanning is added.
class ScanViewfinder extends StatefulWidget {
  const ScanViewfinder({super.key});
  @override
  State<ScanViewfinder> createState() => _ScanViewfinderState();
}

class _ScanViewfinderState extends State<ScanViewfinder>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep
        ..stop()
        ..value = .5;
    } else if (!_sweep.isAnimating) {
      _sweep.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 1.15,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(AppRadii.large),
        ),
        child: AnimatedBuilder(
          animation: _sweep,
          builder: (context, _) => CustomPaint(
            painter: _ScanViewfinderPainter(
              Curves.easeInOutSine.transform(_sweep.value),
            ),
            child: const Center(
              child: Icon(Icons.qr_code_2, size: 72, color: Color(0x33FFFFFF)),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ScanViewfinderPainter extends CustomPainter {
  _ScanViewfinderPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide * .62;
    final frame = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    const arm = 26.0;
    final bracket = Paint()
      ..color = AppColors.paper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final (corner, dx, dy) in [
      (frame.topLeft, 1.0, 1.0),
      (frame.topRight, -1.0, 1.0),
      (frame.bottomLeft, 1.0, -1.0),
      (frame.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy + arm * dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx + arm * dx, corner.dy),
        bracket,
      );
    }
    final y = frame.top + 10 + (frame.height - 20) * t;
    canvas.drawLine(
      Offset(frame.left + 10, y),
      Offset(frame.right - 10, y),
      Paint()
        ..color = AppColors.oliveLight
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ScanViewfinderPainter oldDelegate) => oldDelegate.t != t;
}
