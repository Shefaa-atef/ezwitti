// AI-assisted change: Visual system of black ink on white paper, with olive, sage and clay (taken from the supplied illustrations) as meaningful secondary colours, and a directional page transition.
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ink-on-paper palette. Black and white carry the interface, including
/// everything about account types. The secondary colours always mean
/// something: olive is available, meals and success; clay is sold out and
/// Ezwitti-original; sage is a quiet highlight. Each hue has a soft tint for
/// surfaces and a light tone for figures on ink.
abstract final class AppColors {
  static const ink = Color(0xFF111110);
  static const paper = Color(0xFFFFFFFF);
  static const mist = Color(0xFFF2F2EF);
  static const line = Color(0xFFE3E3DF);
  static const muted = Color(0xFF6B6B66);
  static const faint = Color(0xFF9A9A94);
  static const olive = Color(0xFF2F5D50);
  static const oliveSoft = Color(0xFFDCE8E2);
  static const oliveLight = Color(0xFF9FD0B8);
  static const sage = Color(0xFFB8C9B0);
  static const sageDeep = Color(0xFF51704B);
  static const sageSoft = Color(0xFFE9EEDC);
  static const clay = Color(0xFF8A5A35);
  static const claySoft = Color(0xFFF4E7DA);
  static const clayLight = Color(0xFFE8BA8F);
  static const sand = Color(0xFFEFEBE3);

  /// Destructive actions only, such as deleting the account.
  static const danger = Color(0xFFB3261E);
  static const dangerSoft = Color(0xFFFBE9E7);

  // Kept as aliases so earlier references keep compiling.
  static const background = paper;
  static const green = olive;
  static const wood = clay;
}

/// Three radii only: small controls, media and buttons, large sheets.
abstract final class AppRadii {
  static const small = 6.0;
  static const medium = 12.0;
  static const large = 22.0;
}

/// Motion values shared by every animated surface.
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 180);
  static const base = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 520);
  static const enter = Curves.easeOutCubic;
  static const settle = Cubic(.2, .9, .25, 1.06);

  static Duration of(BuildContext context, Duration value) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : value;
}

const _tabular = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.paper,
    secondary: AppColors.olive,
    onSecondary: AppColors.paper,
    tertiary: AppColors.clay,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    surfaceContainerHighest: AppColors.mist,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
    error: Color(0xFFB3261E),
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadii.medium),
  );
  const buttonText = TextStyle(
    fontFamily: 'Tajawal',
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Tajawal',
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 40,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -.5,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w800,
      ),
      headlineSmall: TextStyle(
        fontSize: 26,
        height: 1.25,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: 1.35,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.6),
      bodyMedium: TextStyle(fontSize: 14, height: 1.6),
      bodySmall: TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.muted),
      labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFeatures: _tabular,
      ),
    ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.paper,
        disabledBackgroundColor: AppColors.mist,
        disabledForegroundColor: AppColors.faint,
        minimumSize: const Size(double.infinity, 56),
        shape: buttonShape,
        textStyle: buttonText,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size(double.infinity, 54),
        shape: buttonShape,
        side: const BorderSide(color: AppColors.ink, width: 1.2),
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        textStyle: buttonText.copyWith(fontSize: 15),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size(48, 48),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.mist,
      hintStyle: const TextStyle(color: AppColors.muted),
      prefixIconColor: AppColors.ink,
      suffixIconColor: AppColors.ink,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        borderSide: const BorderSide(color: AppColors.ink, width: 1.2),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.ink
            : Colors.transparent,
      ),
      side: const BorderSide(color: AppColors.ink, width: 1.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.small - 2),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.ink,
        selectedForegroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.ink, width: 1.2),
        textStyle: buttonText.copyWith(fontSize: 15),
        minimumSize: const Size(0, 48),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: 'Tajawal',
        color: AppColors.paper,
        fontSize: 15,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    listTileTheme: const ListTileThemeData(iconColor: AppColors.ink),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.paper),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.ink
            : const Color(0xFFCFCFCA),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: InkPageTransitionsBuilder(),
        TargetPlatform.fuchsia: InkPageTransitionsBuilder(),
        TargetPlatform.linux: InkPageTransitionsBuilder(),
        TargetPlatform.windows: InkPageTransitionsBuilder(),
      },
    ),
  );
}

/// A short slide in the reading direction with a fade. The page underneath
/// drifts back slightly so the new page reads as placed on top of it.
class InkPageTransitionsBuilder extends PageTransitionsBuilder {
  const InkPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final direction = rtl ? -1.0 : 1.0;
    final incoming = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
    );
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: Offset(-.06 * direction, 0),
      ).animate(outgoing),
      child: SlideTransition(
        position: Tween(
          begin: Offset(.14 * direction, 0),
          end: Offset.zero,
        ).animate(incoming),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, .7, curve: Curves.easeOut),
          ),
          child: ColoredBox(color: AppColors.paper, child: child),
        ),
      ),
    );
  }
}
