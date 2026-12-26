import 'package:flutter/material.dart';

/// The visual language for Arrow Flow: deep ink, electric blue and a quiet
/// mint accent on a soft puzzle-board canvas.
class ArrowFlowPalette {
  const ArrowFlowPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.ink,
    required this.mutedInk,
    required this.outline,
    required this.board,
    required this.grid,
    required this.turnTile,
    required this.turnArrow,
    required this.arrowBlue,
    required this.arrowAmber,
    required this.success,
    required this.warning,
    required this.danger,
    required this.hint,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color ink;
  final Color mutedInk;
  final Color outline;
  final Color board;
  final Color grid;
  final Color turnTile;
  final Color turnArrow;
  final Color arrowBlue;
  final Color arrowAmber;
  final Color success;
  final Color warning;
  final Color danger;
  final Color hint;

  static const light = ArrowFlowPalette(
    canvas: Color(0xFFF5F7FC),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEAF0FA),
    ink: Color(0xFF17233D),
    mutedInk: Color(0xFF61708C),
    outline: Color(0xFFD7DFEE),
    board: Color(0xFFFFFFFF),
    grid: Color(0xFFE1E7F0),
    turnTile: Color(0xFFDDF3EF),
    turnArrow: Color(0xFF138C80),
    arrowBlue: Color(0xFF3978D5),
    arrowAmber: Color(0xFFD89018),
    success: Color(0xFF168A58),
    warning: Color(0xFFD89018),
    danger: Color(0xFFC9495C),
    hint: Color(0xFFF2B63D),
  );

  static const dark = ArrowFlowPalette(
    canvas: Color(0xFF0F172A),
    surface: Color(0xFF17233D),
    surfaceElevated: Color(0xFF1E2D4B),
    surfaceMuted: Color(0xFF223452),
    ink: Color(0xFFF4F7FF),
    mutedInk: Color(0xFFB3C0D8),
    outline: Color(0xFF344867),
    board: Color(0xFF192943),
    grid: Color(0xFF304463),
    turnTile: Color(0xFF164C4E),
    turnArrow: Color(0xFF63D5C8),
    arrowBlue: Color(0xFF73A6FF),
    arrowAmber: Color(0xFFFFC85C),
    success: Color(0xFF5DD49B),
    warning: Color(0xFFFFC85C),
    danger: Color(0xFFFF8290),
    hint: Color(0xFFFFD46B),
  );

  static ArrowFlowPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class ArrowFlowTheme {
  static ThemeData light() =>
      _build(brightness: Brightness.light, palette: ArrowFlowPalette.light);

  static ThemeData dark() =>
      _build(brightness: Brightness.dark, palette: ArrowFlowPalette.dark);

  static ThemeData _build({
    required Brightness brightness,
    required ArrowFlowPalette palette,
  }) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: palette.arrowBlue,
          brightness: brightness,
        ).copyWith(
          primary: palette.arrowBlue,
          secondary: palette.turnArrow,
          surface: palette.surface,
          error: palette.danger,
        );

    final textTheme = Typography.material2021(platform: TargetPlatform.android)
        .black
        .apply(
          bodyColor: palette.ink,
          displayColor: palette.ink,
          fontFamily: 'sans',
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      textTheme: textTheme.copyWith(
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -1.2,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: palette.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.outline),
        ),
      ),
      dividerTheme: DividerThemeData(color: palette.outline, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          side: BorderSide(color: palette.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: palette.mutedInk,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surfaceMuted,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(color: palette.ink, fontWeight: FontWeight.w700),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.arrowBlue,
        linearTrackColor: palette.outline,
      ),
    );
  }
}
