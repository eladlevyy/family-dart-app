import 'package:flutter/material.dart';

/// Centralized design tokens for the Kids Chores app.
/// All visual values (colors, spacing, typography, radii, shadows, motion) are defined here.
/// Feature components should ONLY reference these tokens, never raw values.
class AppTokens {
  AppTokens._();

  // =========================================================================
  // COLORS - Semantic color tokens
  // =========================================================================

  /// Primary brand color - hot coral pink
  static const Color primary = Color(0xFFFF3D6E);
  /// Primary color for dark theme
  static const Color primaryDark = Color(0xFFFF7A9A);
  /// Secondary brand color - electric mint
  static const Color secondary = Color(0xFF00E0C6);
  /// Secondary color for dark theme
  static const Color secondaryDark = Color(0xFF5CFFE8);
  /// Accent - electric violet
  static const Color accent = Color(0xFFB14EFF);
  /// Points / stars
  static const Color sunshine = Color(0xFFFFD000);

  /// Background for light theme - bright peach
  static const Color surfaceLight = Color(0xFFFFE7C2);
  /// Background for dark theme - rich grape
  static const Color surfaceDark = Color(0xFF241436);
  /// Card/elevated surface for light theme
  static const Color cardLight = Color(0xFFFFFCF9);
  /// Card/elevated surface for dark theme
  static const Color cardDark = Color(0xFF2B2336);
  /// App bar background for light theme
  static const Color appBarLight = Color(0xFFFFF3EA);
  /// App bar background for dark theme
  static const Color appBarDark = Color(0xFF2B2336);

  /// Text primary for light theme - warm near-black
  static const Color textPrimaryLight = Color(0xFF2B1B16);
  /// Text primary for dark theme - cream
  static const Color textPrimaryDark = Color(0xFFFFF6EF);
  /// Text on primary color (buttons, etc.)
  static const Color textOnPrimary = Colors.white;

  /// Status colors - success
  static const Color success = Color(0xFF00D26A);
  /// Status colors - warning
  static const Color warning = Color(0xFFFFC300);
  /// Status colors - error/danger
  static const Color error = Color(0xFFFF3B4A);
  /// Status colors - info
  static const Color info = Color(0xFF3D9FFF);

  static const List<Color> kidPalette = [
    Color(0xFFFF3D6E),
    Color(0xFFB14EFF),
    Color(0xFF00E0C6),
    Color(0xFFFFD000),
    Color(0xFF3D9FFF),
    Color(0xFFFF7A1A),
    Color(0xFF00D26A),
    Color(0xFFFF5AD5),
  ];

  static Color kidColor(String key) =>
      kidPalette[key.hashCode.abs() % kidPalette.length];

  static Color fromArgb(int? argb, Color fallback) =>
      argb == null ? fallback : Color(argb);
  /// Overdue indicator - uses error color
  static const Color overdue = error;
  /// Pending indicator - uses primary
  static const Color pending = primary;
  /// In-progress indicator - uses warning
  static const Color inProgress = warning;
  /// Completed indicator - uses success
  static const Color completed = success;

  /// Child avatar background for light theme
  static const Color avatarBgLight = Color(0xFFFFE0B2);
  /// Child avatar background for dark theme
  static const Color avatarBgDark = Color(0xFF3E2723);

  /// Divider color for light theme
  static const Color dividerLight = Color(0xFFE0E0E0);
  /// Divider color for dark theme
  static const Color dividerDark = Color(0xFF333333);

  /// Input fill for light theme
  static const Color inputFillLight = Colors.white;
  /// Input fill for dark theme
  static const Color inputFillDark = Color(0xFF2C2C2C);

  /// Input border for light theme
  static const Color inputBorderLight = Color(0xFFE0E0E0);
  /// Input border for dark theme
  static const Color inputBorderDark = Color(0xFF444444);

  /// Input focused border for light theme
  static const Color inputFocusedBorderLight = primary;
  /// Input focused border for dark theme
  static const Color inputFocusedBorderDark = primaryDark;

  /// Input error border
  static const Color inputErrorBorder = Color(0xFFEF5350);

  /// SnackBar background for light theme
  static const Color snackBarLight = Color(0xFF333333);
  /// SnackBar background for dark theme
  static const Color snackBarDark = Color(0xFF444444);

  // =========================================================================
  // SPACING - 8px base unit system
  // =========================================================================

  /// 4px - micro spacing
  static const double spaceXs = 4.0;
  /// 8px - base unit
  static const double spaceSm = 8.0;
  /// 12px - small+ spacing
  static const double spaceMd = 12.0;
  /// 16px - standard spacing
  static const double spaceLg = 16.0;
  /// 20px - medium spacing
  static const double spaceXl = 20.0;
  /// 24px - large spacing
  static const double space2xl = 24.0;
  /// 32px - extra large spacing
  static const double space3xl = 32.0;
  /// 48px - huge spacing
  static const double space4xl = 48.0;

  // =========================================================================
  // BORDER RADII
  // =========================================================================

  /// 10px - small radius (chips, badges)
  static const double radiusSm = 10.0;
  /// 16px - medium radius (buttons, inputs)
  static const double radiusMd = 16.0;
  /// 22px - large radius (cards)
  static const double radiusLg = 22.0;
  /// 28px - extra large radius (FAB, primary buttons)
  static const double radiusXl = 28.0;
  /// 32px - dialog radius
  static const double radius2xl = 32.0;
  /// Fully rounded (avatar, chips)
  static const double radiusFull = 9999.0;

  // =========================================================================
  // ELEVATION / SHADOWS
  // =========================================================================

  /// Level 1 - subtle (cards in lists)
  static const double elevation1 = 1.0;
  /// Level 2 - standard (cards)
  static const double elevation2 = 2.0;
  /// Level 3 - raised (modals, FAB)
  static const double elevation3 = 4.0;
  /// Level 4 - floating (dialogs, sheets)
  static const double elevation4 = 8.0;

  // =========================================================================
  // TYPOGRAPHY
  // =========================================================================

  /// Font family — Nunito via google_fonts
  static const String fontFamily = 'Nunito';

  /// Display large - 57px (rarely used)
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    height: 1.12,
  );

  /// Display medium - 45px
  static const TextStyle displayMedium = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.16,
  );

  /// Display small - 36px
  static const TextStyle displaySmall = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.22,
  );

  /// Headline large - 32px (screen titles)
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.25,
  );

  /// Headline medium - 28px (section headers)
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.29,
  );

  /// Headline small - 24px (card titles)
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.33,
  );

  /// Title large - 22px (app bar title)
  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.27,
  );

  /// Title medium - 16px (list items, buttons)
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
    height: 1.5,
  );

  /// Title small - 14px (chips, labels)
  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
  );

  /// Body large - 16px (primary content)
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.5,
  );

  /// Body medium - 14px (secondary content)
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
  );

  /// Body small - 12px (captions, hints)
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
  );

  /// Label large - 14px (form labels)
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
  );

  /// Label medium - 12px (chip text)
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.33,
  );

  /// Label small - 11px (micro labels)
  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.45,
  );

  // =========================================================================
  // MOTION / ANIMATION
  // =========================================================================

  /// Fast - 150ms (button press, hover)
  static const Duration motionFast = Duration(milliseconds: 150);
  /// Medium - 250ms (transitions, dialogs)
  static const Duration motionMedium = Duration(milliseconds: 250);
  /// Slow - 350ms (page transitions)
  static const Duration motionSlow = Duration(milliseconds: 350);
  /// Celebration burst when a chore is finished
  static const Duration motionCelebrate = Duration(milliseconds: 2400);

  /// Standard easing curve
  static const Curve easingStandard = Curves.easeInOut;
  /// Emphasized easing (for important transitions)
  static const Curve easingEmphasized = Curves.easeOutCubic;
  /// Decelerate easing (for dismissing)
  static const Curve easingDecelerate = Curves.decelerate;

  // =========================================================================
  // ICON SIZES
  // =========================================================================

  /// 16px - small icons (inline, chips)
  static const double iconXs = 16.0;
  /// 20px - standard icons (buttons, list items)
  static const double iconSm = 20.0;
  /// 24px - medium icons (app bar actions)
  static const double iconMd = 24.0;
  /// 28px - large icons (FAB)
  static const double iconLg = 28.0;
  /// 36px - extra large (feature icons)
  static const double iconXl = 36.0;

  // =========================================================================
  // COMPONENT-SPECIFIC DEFAULTS
  // =========================================================================

  /// Default card margin
  static const EdgeInsets cardMargin = EdgeInsets.symmetric(
    horizontal: spaceLg,
    vertical: spaceSm,
  );

  /// Default card padding
  static const EdgeInsets cardPadding = EdgeInsets.all(spaceLg);

  /// Default screen padding
  static const EdgeInsets screenPadding = EdgeInsets.all(spaceLg);

  /// Default dialog padding
  static const EdgeInsets dialogPadding = EdgeInsets.all(space2xl);

  /// Default input padding
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: spaceLg,
    vertical: spaceLg,
  );

  /// Default button padding
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: space2xl,
    vertical: spaceMd,
  );

  /// Default chip padding
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: spaceMd,
    vertical: spaceXs,
  );

  /// Default list tile padding
  static const EdgeInsets listTilePadding = EdgeInsets.symmetric(
    horizontal: spaceLg,
    vertical: spaceMd,
  );

  /// Default divider thickness
  static const double dividerThickness = 1.0;

  /// Default snackbar border radius
  static const double snackbarRadius = 16.0;
}

/// Extension to easily access tokens from BuildContext
extension AppTokensContext on BuildContext {
  /// Get light theme tokens
  AppTokensLight get lightTokens => const AppTokensLight();

  /// Get dark theme tokens
  AppTokensDark get darkTokens => const AppTokensDark();

  /// Get tokens matching current theme brightness
  AppTokensBase get tokens => Theme.of(this).brightness == Brightness.light
      ? const AppTokensLight()
      : const AppTokensDark();
}

/// Light theme token values
class AppTokensLight extends AppTokensBase {
  const AppTokensLight();

  @override
  Color get primary => AppTokens.primary;
  @override
  Color get secondary => AppTokens.secondary;
  @override
  Color get surface => AppTokens.surfaceLight;
  @override
  Color get card => AppTokens.cardLight;
  @override
  Color get appBar => AppTokens.appBarLight;
  @override
  Color get textPrimary => AppTokens.textPrimaryLight;
  @override
  Color get textOnPrimary => AppTokens.textOnPrimary;
  @override
  Color get success => AppTokens.success;
  @override
  Color get warning => AppTokens.warning;
  @override
  Color get error => AppTokens.error;
  @override
  Color get info => AppTokens.info;
  @override
  Color get overdue => AppTokens.overdue;
  @override
  Color get pending => AppTokens.pending;
  @override
  Color get inProgress => AppTokens.inProgress;
  @override
  Color get completed => AppTokens.completed;
  @override
  Color get avatarBg => AppTokens.avatarBgLight;
  @override
  Color get divider => AppTokens.dividerLight;
  @override
  Color get inputFill => AppTokens.inputFillLight;
  @override
  Color get inputBorder => AppTokens.inputBorderLight;
  @override
  Color get inputFocusedBorder => AppTokens.inputFocusedBorderLight;
  @override
  Color get inputErrorBorder => AppTokens.inputErrorBorder;
  @override
  Color get snackBar => AppTokens.snackBarLight;
  @override
  Color get accent => AppTokens.accent;
  @override
  Color get sunshine => AppTokens.sunshine;
}

/// Dark theme token values
class AppTokensDark extends AppTokensBase {
  const AppTokensDark();

  @override
  Color get primary => AppTokens.primaryDark;
  @override
  Color get secondary => AppTokens.secondaryDark;
  @override
  Color get surface => AppTokens.surfaceDark;
  @override
  Color get card => AppTokens.cardDark;
  @override
  Color get appBar => AppTokens.appBarDark;
  @override
  Color get textPrimary => AppTokens.textPrimaryDark;
  @override
  Color get textOnPrimary => AppTokens.textOnPrimary;
  @override
  Color get success => AppTokens.success;
  @override
  Color get warning => AppTokens.warning;
  @override
  Color get error => AppTokens.error;
  @override
  Color get info => AppTokens.info;
  @override
  Color get overdue => AppTokens.overdue;
  @override
  Color get pending => AppTokens.pending;
  @override
  Color get inProgress => AppTokens.inProgress;
  @override
  Color get completed => AppTokens.completed;
  @override
  Color get avatarBg => AppTokens.avatarBgDark;
  @override
  Color get divider => AppTokens.dividerDark;
  @override
  Color get inputFill => AppTokens.inputFillDark;
  @override
  Color get inputBorder => AppTokens.inputBorderDark;
  @override
  Color get inputFocusedBorder => AppTokens.inputFocusedBorderDark;
  @override
  Color get inputErrorBorder => AppTokens.inputErrorBorder;
  @override
  Color get snackBar => AppTokens.snackBarDark;
  @override
  Color get accent => AppTokens.accent;
  @override
  Color get sunshine => AppTokens.sunshine;
}

/// Base class for theme-specific tokens
abstract class AppTokensBase {
  const AppTokensBase();
  Color get primary;
  Color get secondary;
  Color get surface;
  Color get card;
  Color get appBar;
  Color get textPrimary;
  Color get textOnPrimary;
  Color get success;
  Color get warning;
  Color get error;
  Color get info;
  Color get overdue;
  Color get pending;
  Color get inProgress;
  Color get completed;
  Color get avatarBg;
  Color get divider;
  Color get inputFill;
  Color get inputBorder;
  Color get inputFocusedBorder;
  Color get inputErrorBorder;
  Color get snackBar;
  Color get accent;
  Color get sunshine;

  Color get textMuted => textPrimary.withValues(alpha: 0.62);

  List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.14),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}