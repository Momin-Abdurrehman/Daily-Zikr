import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'reduced_motion.dart'
    if (dart.library.js_interop) 'reduced_motion_web.dart';

class _WebFade extends PageTransitionsBuilder {
  const _WebFade();

  @override
  Duration get transitionDuration =>
      prefersReducedMotion ? Duration.zero : const Duration(milliseconds: 180);

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (prefersReducedMotion || MediaQuery.disableAnimationsOf(context))
      return child;
    return FadeTransition(opacity: animation, child: child);
  }
}

class AppTheme {
  // Islamic Color Palette
  static const Color primaryGreen = Color(0xFF254535);
  static const Color lightGreen = Color(0xFF427455);
  static const Color accentGold = Color(0xFF627565);
  static const Color cream = Color(0xFFF8F5F0);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCard = Color(0xFF2D2D2D);

  // Text Sizes
  static const double arabicTextSize = 26.0;
  static const double englishTextSize = 16.0;
  static const double titleTextSize = 22.0;

  // Arabic Text Style - supports Nastaliq (Indo-Pak) and Naskh (Standard)
  static TextStyle arabicStyle({
    double fontSize = arabicTextSize,
    Color? color,
    FontWeight fontWeight = FontWeight.normal,
    String fontFamily = 'NotoNastaliqUrdu',
  }) {
    final isNastaliq = fontFamily == 'NotoNastaliqUrdu';
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: isNastaliq ? const ['NotoNaskhArabic'] : null,
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: isNastaliq ? 2.2 : 1.6,
    );
  }

  // English Text Style
  static TextStyle englishStyle({
    double fontSize = englishTextSize,
    Color? color,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: 1.5,
    );
  }

  static final lightTheme = _theme(Brightness.light);
  static final darkTheme = _theme(Brightness.dark);
  static const readerWidth = 1168.0;

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? darkBackground : cream;
    final ink = dark ? const Color(0xffedf0eb) : const Color(0xff12231b);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primaryGreen,
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xffa5cbb1) : primaryGreen,
          onPrimary: dark ? darkBackground : Colors.white,
          surface: surface,
          onSurface: ink,
        );
    final line = dark ? const Color(0xff3c4841) : const Color(0xffd6dad5);
    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: kIsWeb
          ? PageTransitionsTheme(
              builders: {
                for (final platform in TargetPlatform.values)
                  platform: const _WebFade(),
              },
            )
          : null,
      fontFamilyFallback: const ['NotoNaskhArabic'],
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: line)),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
