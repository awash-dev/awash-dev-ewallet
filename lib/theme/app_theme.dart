import 'package:material_ui/material_ui.dart';

/// Absher design tokens for light and dark themes.
///
/// [AppColors] holds the raw palette: the brand swatches (emerald, blue, gold,
/// crimson) plus the dark and light neutral ramps. Widgets should read colors
/// through [WalletColors.of] so every screen adapts to the active theme.
class AppColors {
  AppColors._();

  // === Brand (Awash Dev eWallet) ===
  static const primary = Color(0xFF064E3B);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFD1FAE5);
  static const onPrimaryContainer = Color(0xFF064E3B);

  static const accent = Color(0xFF10B981);

  static const secondary = Color(0xFF10B981);
  static const onSecondary = Color(0xFF003916);
  static const secondaryContainer = Color(0xFF064E3B);
  static const onSecondaryContainer = Color(0xFFD1FAE5);

  static const tertiary = Color(0xFFF59E0B);
  static const onTertiary = Color(0xFF3F2E00);
  static const tertiaryContainer = Color(0xFFCA9A00);
  static const onTertiaryContainer = Color(0xFF251A00);

  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000A);
  static const onErrorContainer = Color(0xFFFFDAD6);

  // === Card palette ===
  static const cardSky = Color(0xFF22A7E0);
  static const onCardSky = Color(0xFF001E2D);
  static const cardGold = Color(0xFFF3E3A2);
  static const onCardGold = Color(0xFF251A00);
  static const cardCrimson = Color(0xFFD81B60);
  static const onCardCrimson = Color(0xFFFFFFFF);
  static const cardSlate = Color(0xFF3D434D);
  static const onCardSlate = Color(0xFFEEF1F6);

  // === Dark surface ===
  static const surface = Color(0xFF0D1117);
  static const surfaceContainerLowest = Color(0xFF0A0E14);
  static const surfaceContainerLow = Color(0xFF121820);
  static const surfaceContainer = Color(0xFF161D26);
  static const surfaceContainerHigh = Color(0xFF1E2630);
  static const surfaceContainerHighest = Color(0xFF263040);
  static const onSurface = Color(0xFFE0E3E8);
  static const surfaceVariant = Color(0xFF3D434D);
  static const onSurfaceVariant = Color(0xFFC3C7CC);
  static const outline = Color(0xFF8D9196);
  static const outlineVariant = Color(0xFF43474C);

  // === Light surface ===
  static const lightSurface = Color(0xFFF6F8F7);
  static const lightSurfaceContainerHigh = Color(0xFFE8ECEA);
  static const lightSurfaceContainerHighest = Color(0xFFDCE2DF);
  static const lightOnSurface = Color(0xFF1C2024);
  static const lightOnSurfaceVariant = Color(0xFF43474C);
  static const lightCardSlate = Color(0xFFFFFFFF);
  static const lightOnCardSlate = Color(0xFF1C2024);
  static const lightOutlineVariant = Color(0xFFB9BFC5);

  // === Light accents (readable on light surfaces) ===
  static const lightPrimary = Color(0xFF0B7A3E);
  static const lightOnPrimary = Color(0xFFFFFFFF);
  static const lightSecondary = Color(0xFF00658A);
  static const lightTertiary = Color(0xFF8A6500);
  static const lightError = Color(0xFFB3261E);
  static const lightOnError = Color(0xFFFFFFFF);
  static const lightErrorContainer = Color(0xFFFFDAD6);
  static const lightOnErrorContainer = Color(0xFF410002);
  static const lightOutline = Color(0xFF74777C);
}

/// Theme-aware colors resolved from the active [ColorScheme].
///
/// [WalletColors.of] reads `Theme.of(context).colorScheme` so screens follow
/// the active light/dark theme automatically. The static [dark] and [light]
/// instances mirror the two app themes for tests and non-widget use.
class WalletColors {
  const WalletColors._(this._scheme);

  final ColorScheme _scheme;

  bool get isDark => _scheme.brightness == Brightness.dark;

  /// Decorative category card swatches (intentionally the same in both modes).
  static const cardSky = AppColors.cardSky;
  static const onCardSky = AppColors.onCardSky;
  static const cardGold = AppColors.cardGold;
  static const onCardGold = AppColors.onCardGold;
  static const cardCrimson = AppColors.cardCrimson;
  static const onCardCrimson = AppColors.onCardCrimson;

  static final WalletColors dark = WalletColors._(_buildScheme(true));
  static final WalletColors light = WalletColors._(_buildScheme(false));

  static WalletColors of(BuildContext context) =>
      WalletColors._(Theme.of(context).colorScheme);

  // Backgrounds & neutral containers.
  Color get surface => _scheme.surface;

  Color get surfaceContainerHigh => _scheme.surfaceContainerHigh;

  Color get surfaceContainerHighest => _scheme.surfaceContainerHighest;

  // Cards.
  Color get card => _scheme.surfaceContainer;

  Color get onCard => _scheme.onSurface;

  // Text & icons.
  Color get onSurface => _scheme.onSurface;

  Color get onSurfaceVariant => _scheme.onSurfaceVariant;

  Color get outline => _scheme.outline;

  Color get outlineVariant => _scheme.outlineVariant;

  // Brand accents.
  Color get primary => _scheme.primary;

  Color get onPrimary => _scheme.onPrimary;

  Color get primaryContainer => _scheme.primaryContainer;

  Color get onPrimaryContainer => _scheme.onPrimaryContainer;

  Color get secondary => _scheme.secondary;

  Color get onSecondary => _scheme.onSecondary;

  Color get secondaryContainer => _scheme.secondaryContainer;

  Color get onSecondaryContainer => _scheme.onSecondaryContainer;

  Color get tertiary => _scheme.tertiary;

  Color get onTertiary => _scheme.onTertiary;

  Color get error => _scheme.error;

  Color get onError => _scheme.onError;

  Color get errorContainer => _scheme.errorContainer;

  Color get onErrorContainer => _scheme.onErrorContainer;

  // Elevation shadow.
  Color get cardShadow =>
      isDark ? const Color(0x66000000) : const Color(0x1F000000);
}

/// Single source of truth for the light and dark color schemes.
ColorScheme _buildScheme(bool isDark) {
  final surface = isDark ? AppColors.surface : AppColors.lightSurface;
  final surfaceHigh = isDark
      ? AppColors.surfaceContainerHigh
      : AppColors.lightSurfaceContainerHigh;
  final surfaceHighest = isDark
      ? AppColors.surfaceContainerHighest
      : AppColors.lightSurfaceContainerHighest;
  final card = isDark ? AppColors.cardSlate : AppColors.lightCardSlate;
  final onSurface = isDark ? AppColors.onSurface : AppColors.lightOnSurface;
  final onSurfaceVariant = isDark
      ? AppColors.onSurfaceVariant
      : AppColors.lightOnSurfaceVariant;
  return ColorScheme(
    brightness: isDark ? Brightness.dark : Brightness.light,
    primary: isDark ? AppColors.accent : AppColors.primary,
    onPrimary: isDark ? const Color(0xFF003916) : Colors.white,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: isDark ? AppColors.secondary : AppColors.lightSecondary,
    onSecondary: isDark ? AppColors.onSecondary : Colors.white,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: isDark ? AppColors.tertiary : AppColors.lightTertiary,
    onTertiary: isDark ? AppColors.onTertiary : Colors.white,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: isDark ? AppColors.error : AppColors.lightError,
    onError: isDark ? AppColors.onError : AppColors.lightOnError,
    errorContainer: isDark
        ? AppColors.errorContainer
        : AppColors.lightErrorContainer,
    onErrorContainer: isDark
        ? AppColors.onErrorContainer
        : AppColors.lightOnErrorContainer,
    surface: surface,
    onSurface: onSurface,
    onSurfaceVariant: onSurfaceVariant,
    surfaceContainerLowest: isDark
        ? AppColors.surfaceContainerLowest
        : Colors.white,
    surfaceContainerLow: isDark
        ? AppColors.surfaceContainerLow
        : const Color(0xFFF0F2F5),
    surfaceContainer: card,
    surfaceContainerHigh: surfaceHigh,
    surfaceContainerHighest: surfaceHighest,
    inverseSurface: isDark ? AppColors.onSurface : AppColors.lightOnSurface,
    onInverseSurface: isDark
        ? AppColors.lightOnSurface
        : AppColors.lightSurface,
    inversePrimary: isDark ? AppColors.lightPrimary : AppColors.primary,
    outline: isDark ? AppColors.outline : AppColors.lightOutline,
    outlineVariant: isDark
        ? AppColors.outlineVariant
        : AppColors.lightOutlineVariant,
    shadow: Colors.black,
    scrim: Colors.black,
  );
}

/// Typography scale from the design system.
///
/// Colors are intentionally not baked into the text styles: text inherits the
/// active theme's onSurface color unless a call site overrides it with a
/// [WalletColors] value.
class AppText {
  AppText._();

  static const _cairo = 'Cairo';
  static const _plex = 'IBM Plex Sans Arabic';
  static const _mono = 'Source Code Pro';

  static const displayLarge = TextStyle(
    fontFamily: _cairo,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 44 / 36,
  );
  static const displayLargeMobile = TextStyle(
    fontFamily: _cairo,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
  );
  static const headlineLarge = TextStyle(
    fontFamily: _cairo,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 30 / 22,
  );
  static const headlineMedium = TextStyle(
    fontFamily: _cairo,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 26 / 18,
  );
  static const headlineSmall = TextStyle(
    fontFamily: _cairo,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
  );
  static const titleMedium = TextStyle(
    fontFamily: _plex,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 22 / 15,
  );
  static const bodyMedium = TextStyle(
    fontFamily: _plex,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 22 / 14,
  );
  static const bodySmall = TextStyle(
    fontFamily: _plex,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 18 / 12,
  );
  static const labelLarge = TextStyle(
    fontFamily: _plex,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
  );
  static const labelMedium = TextStyle(
    fontFamily: _plex,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
  );
  static const labelSmall = TextStyle(
    fontFamily: _plex,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 14 / 12,
  );
  static const monoMedium = TextStyle(
    fontFamily: _mono,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    letterSpacing: 0.5,
  );
  static const monoSmall = TextStyle(
    fontFamily: _mono,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.5,
  );
}

/// Shared spacing, radius and motion values.
class AppMetrics {
  AppMetrics._();

  static const gutterXs = 4.0;
  static const gutterSm = 8.0;
  static const gutterMd = 12.0;
  static const gutterLg = 16.0;
  static const gutterXl = 24.0;
  static const section = 28.0;
  static const pageMargin = 16.0;

  static const radiusSm = 6.0;
  static const radiusDefault = 10.0;
  static const radiusMd = 12.0;
  static const radiusLg = 16.0;
  static const radiusXl = 20.0;
  static const radiusFull = 9999.0;

  static const maxContentWidth = 448.0;

  static const stateChange = Duration(milliseconds: 120);
  static const surfaceEnter = Duration(milliseconds: 220);
  static const surfaceExit = Duration(milliseconds: 150);

  /// Compact header height.
  static const headerHeight = 68.0;
}

ThemeData buildWalletTheme({required bool isDark}) {
  final scheme = _buildScheme(isDark);
  final c = WalletColors._(scheme);
  final borderRadiusMd = BorderRadius.circular(AppMetrics.radiusMd);
  final snackBackground = isDark
      ? AppColors.surfaceContainerHighest
      : AppColors.lightOnSurface;
  final snackForeground = isDark ? AppColors.onSurface : AppColors.lightSurface;

  return ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    fontFamily: 'IBM Plex Sans Arabic',
    hoverColor: c.primary.withValues(alpha: 0.08),
    splashColor: c.primary.withValues(alpha: 0.12),
    highlightColor: c.primary.withValues(alpha: 0.06),
    iconTheme: IconThemeData(color: c.onSurfaceVariant, size: 22),
    dividerTheme: DividerThemeData(
      color: c.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: AppText.headlineMedium.copyWith(color: c.onSurface),
      iconTheme: IconThemeData(color: c.onSurface),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
      ),
      titleTextStyle: AppText.headlineMedium.copyWith(color: c.onSurface),
      contentTextStyle: AppText.bodyMedium.copyWith(color: c.onSurface),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceContainerHigh,
      modalBackgroundColor: c.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppMetrics.radiusXl),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        side: BorderSide(color: c.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceContainerHigh,
      hintStyle: AppText.bodyMedium.copyWith(color: c.onSurfaceVariant),
      labelStyle: AppText.labelMedium.copyWith(color: c.onSurfaceVariant),
      border: OutlineInputBorder(
        borderRadius: borderRadiusMd,
        borderSide: BorderSide(color: c.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadiusMd,
        borderSide: BorderSide(color: c.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadiusMd,
        borderSide: BorderSide(color: c.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadiusMd,
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadiusMd,
        borderSide: BorderSide(color: c.error, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: snackBackground,
      contentTextStyle: AppText.bodyMedium.copyWith(color: snackForeground),
      actionTextColor: c.primary,
      shape: RoundedRectangleBorder(borderRadius: borderRadiusMd),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: c.primaryContainer,
      headerForegroundColor: c.onPrimaryContainer,
      dividerColor: c.outlineVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
      ),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return c.onSurfaceVariant.withValues(alpha: 0.38);
        }
        if (states.contains(WidgetState.selected)) return c.onPrimary;
        return c.onSurface;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? c.primary : null;
      }),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? c.onPrimary : c.primary;
      }),
      todayBorder: BorderSide(color: c.primary),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return c.onSurfaceVariant.withValues(alpha: 0.38);
        }
        if (states.contains(WidgetState.selected)) return c.onPrimary;
        return c.onSurface;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? c.primary : null;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? c.onPrimary
            : c.onSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? c.primary
            : c.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? c.primary
            : c.outlineVariant;
      }),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionColor: c.primary.withValues(alpha: 0.35),
      selectionHandleColor: c.primary,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: snackBackground,
        borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
      ),
      textStyle: AppText.labelSmall.copyWith(color: snackForeground),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primary,
        textStyle: AppText.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: c.onSurface),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.primary,
      linearTrackColor: c.surfaceContainerHighest,
      circularTrackColor: c.surfaceContainerHighest,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.onSurfaceVariant,
      textColor: c.onSurface,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: AppText.bodyMedium.copyWith(color: c.onSurface),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.surfaceContainerHigh),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
  );
}
