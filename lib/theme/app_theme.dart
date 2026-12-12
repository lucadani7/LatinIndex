import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Editorial & archival color tokens and typography for LatinIndex.
class LatinIndexTheme {
  LatinIndexTheme._();

  // Core archival palette
  static const Color warmCharcoal = Color(0xFF161412);
  static const Color charcoalCard = Color(0xFF221E1A);
  static const Color charcoalElevated = Color(0xFF2C2722);

  static const Color archivalPaper = Color(0xFFF7F3EB);
  static const Color paperCard = Color(0xFFEFE9DC);
  static const Color paperElevated = Color(0xFFE6DEC9);

  // Editorial accents
  static const Color terracotta = Color(0xFFE05A47);
  static const Color warmOchre = Color(0xFFD99B26);

  // Ink & borders
  static const Color lightInk = Color(0xFF161412);
  static const Color lightMutedInk = Color(0xFF5D554D);
  static const Color lightBorder = Color(0xFFD8CFC0);

  static const Color darkInk = Color(0xFFF7F3EB);
  static const Color darkMutedInk = Color(0xFFB5ABA0);
  static const Color darkBorder = Color(0xFF352F29);

  static TextStyle serifHeading(BuildContext context, {double? fontSize}) {
    final base = Theme.of(context).textTheme.headlineMedium;
    return GoogleFonts.playfairDisplay(
      textStyle: base,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    );
  }

  static TextStyle monoData(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      letterSpacing: 0.2,
    );
  }

  static ThemeData light() {
    final colorScheme = const ColorScheme.light(
      primary: terracotta,
      onPrimary: archivalPaper,
      secondary: warmOchre,
      onSecondary: warmCharcoal,
      surface: archivalPaper,
      onSurface: lightInk,
      surfaceContainerHighest: paperCard,
      surfaceContainerHigh: paperElevated,
      outline: lightBorder,
      outlineVariant: lightBorder,
    );

    final baseText = GoogleFonts.sourceSans3TextTheme(
      ThemeData.light().textTheme,
    ).apply(
      bodyColor: lightInk,
      displayColor: lightInk,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: archivalPaper,
      textTheme: baseText.copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          textStyle: baseText.headlineLarge,
          fontWeight: FontWeight.w700,
          color: lightInk,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          textStyle: baseText.headlineMedium,
          fontWeight: FontWeight.w700,
          color: lightInk,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          textStyle: baseText.headlineSmall,
          fontWeight: FontWeight.w700,
          color: lightInk,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          textStyle: baseText.titleLarge,
          fontWeight: FontWeight.w600,
          color: lightInk,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: archivalPaper,
        foregroundColor: lightInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: paperCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: lightBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: lightBorder,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: paperCard,
        selectedColor: terracotta.withValues(alpha: 0.16),
        side: const BorderSide(color: lightBorder),
        labelStyle: const TextStyle(color: lightInk, fontWeight: FontWeight.w500),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = const ColorScheme.dark(
      primary: terracotta,
      onPrimary: archivalPaper,
      secondary: warmOchre,
      onSecondary: warmCharcoal,
      surface: warmCharcoal,
      onSurface: darkInk,
      surfaceContainerHighest: charcoalCard,
      surfaceContainerHigh: charcoalElevated,
      outline: darkBorder,
      outlineVariant: darkBorder,
    );

    final baseText = GoogleFonts.sourceSans3TextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: darkInk,
      displayColor: darkInk,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: warmCharcoal,
      textTheme: baseText.copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          textStyle: baseText.headlineLarge,
          fontWeight: FontWeight.w700,
          color: darkInk,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          textStyle: baseText.headlineMedium,
          fontWeight: FontWeight.w700,
          color: darkInk,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          textStyle: baseText.headlineSmall,
          fontWeight: FontWeight.w700,
          color: darkInk,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          textStyle: baseText.titleLarge,
          fontWeight: FontWeight.w600,
          color: darkInk,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: warmCharcoal,
        foregroundColor: darkInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: charcoalCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: charcoalCard,
        selectedColor: terracotta.withValues(alpha: 0.24),
        side: const BorderSide(color: darkBorder),
        labelStyle: const TextStyle(color: darkInk, fontWeight: FontWeight.w500),
      ),
    );
  }
}
