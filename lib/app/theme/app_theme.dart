import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:streak/app/theme/app_font.dart';
import 'package:streak/app/theme/app_palette.dart';
import 'package:streak/app/theme/app_tokens.dart';
import 'package:streak/app/theme/color_themes.dart';
import 'package:streak/app/theme/eva_theme.dart';
import 'package:streak/core/express/express_type.dart';
import 'package:streak/core/minimal/minimal_type.dart';
import 'package:streak/core/utils/responsive.dart';

class AppTheme {
  const AppTheme._();

  static const _fontFamily = 'Figtree';
  static const classicFont = 'GoogleSansRounded';

  static bool isClassic(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.fontFamily == classicFont;

  static ThemeData light([Color? accent, int style = 0, ColorTheme? colors]) =>
      _build(Brightness.light, accent ?? AppPalette.brand, style, colors);
  static ThemeData dark([Color? accent, int style = 0, ColorTheme? colors]) =>
      _build(Brightness.dark, accent ?? AppPalette.brand, style, colors);

  static Color _readableOn(Color fill, Color dark) {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
    }

    return contrast(fill, dark) >= contrast(fill, Colors.white)
        ? dark
        : Colors.white;
  }

  static ColorScheme _paint(ColorScheme scheme, ThemeColors c) {
    final ink = scheme.brightness == Brightness.dark ? c.background : c.text;
    return scheme.copyWith(
      primary: c.accent,
      onPrimary: _readableOn(c.accent, ink),
      surface: c.background,
      onSurface: c.text,
      onSurfaceVariant: c.muted,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.card,
      surfaceContainer: c.card,
      surfaceContainerHigh: c.high,
      surfaceContainerHighest: c.highest,
      outline: c.muted,
      outlineVariant: c.outline,
      error: c.danger,
      onError: _readableOn(c.danger, ink),
    );
  }

  static AppTokens _tokens(bool isDark, ThemeColors? c) => c == null
      ? (isDark ? AppTokens.dark : AppTokens.light)
      : AppTokens(
          success: c.success,
          warning: c.warning,
          danger: c.danger,
          info: c.info,
          muted: c.muted,
        );

  static EvaTokens _evaTokens(bool isDark, ColorTheme? theme) => EvaTokens
      .forTheme(theme, isDark ? Brightness.dark : Brightness.light);

  /// EVA-UI chrome: square corners, the orange monitor frame as the
  /// border colour. Only returned for Eva variants; other themes keep
  /// their rounded defaults.
  static ButtonStyle _evaButton(
    Color fill,
    Color foreground, {
    bool outline = false,
    String? fallback,
  }) =>
      ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          outline ? Colors.transparent : fill,
        ),
        foregroundColor: WidgetStatePropertyAll(foreground),
        side: outline
            ? WidgetStatePropertyAll(BorderSide(color: fill, width: 1.5))
            : const WidgetStatePropertyAll(BorderSide.none),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: evaCondensedFamily,
            fontFamilyFallback: evaFallback(fallback),
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: foreground,
          ),
        ),
      );

  static InputDecorationThemeData _evaInput(
    Color frame,
    Color soft,
  ) {
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationThemeData(
      border: edge(soft, 1.5),
      enabledBorder: edge(soft, 1.5),
      focusedBorder: edge(frame, 2),
      errorBorder: edge(soft, 1.5),
      focusedErrorBorder: edge(frame, 2),
    );
  }

  /// EVA-UI type for a whole text theme: League Gothic display faces for
  /// the big styles, Barlow Condensed telop for titles/body/labels, with
  /// the app style's own font as fallback for non-Latin glyphs.
  static TextTheme _evaTextTheme(TextTheme base, String? fallback) {
    TextStyle? swap(
      TextStyle? s,
      String family, {
      FontWeight? weight,
      double? spacing,
    }) =>
        s?.copyWith(
          fontFamily: family,
          fontFamilyFallback: evaFallback(fallback),
          fontWeight: weight ?? s.fontWeight,
          letterSpacing: spacing ?? s.letterSpacing,
        );
    const display = FontWeight.w400;
    return base.copyWith(
      displayLarge: swap(base.displayLarge, evaDisplayFamily, weight: display),
      displayMedium:
          swap(base.displayMedium, evaDisplayFamily, weight: display),
      displaySmall: swap(base.displaySmall, evaDisplayFamily, weight: display),
      headlineLarge:
          swap(base.headlineLarge, evaDisplayFamily, weight: display),
      headlineMedium:
          swap(base.headlineMedium, evaDisplayFamily, weight: display),
      headlineSmall:
          swap(base.headlineSmall, evaDisplayFamily, weight: display),
      titleLarge: swap(base.titleLarge, evaCondensedFamily,
          weight: FontWeight.w700),
      titleMedium: swap(base.titleMedium, evaCondensedFamily,
          weight: FontWeight.w600),
      titleSmall: swap(base.titleSmall, evaCondensedFamily,
          weight: FontWeight.w600),
      bodyLarge: swap(base.bodyLarge, evaCondensedFamily),
      bodyMedium: swap(base.bodyMedium, evaCondensedFamily),
      bodySmall: swap(base.bodySmall, evaCondensedFamily),
      labelLarge: swap(base.labelLarge, evaCondensedFamily,
          weight: FontWeight.w700, spacing: 0.6),
      labelMedium: swap(base.labelMedium, evaCondensedFamily,
          weight: FontWeight.w600),
      labelSmall: swap(base.labelSmall, evaCondensedFamily,
          weight: FontWeight.w600),
    );
  }

  /// Full EVA-UI chrome for Material surfaces: square shapes with the
  /// monitor frame everywhere the theme can reach (the custom widgets
  /// layer their own Eva details on top). Applied via [ThemeData.copyWith]
  /// so classic/minimal/express keep their constructors untouched.
  static ThemeData _evaWrap(
    ThemeData data,
    ColorScheme scheme,
    EvaTokens tokens,
    String? fallback,
  ) {
    final frame = tokens.frame;
    RoundedRectangleBorder square(double r, double w) =>
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r),
          side: BorderSide(color: frame, width: w),
        );
    return data.copyWith(
      fontFamily: evaCondensedFamily,
      fontFamilyFallback: evaFallback(fallback),
      textTheme: _evaTextTheme(data.textTheme, fallback),
      appBarTheme: data.appBarTheme.copyWith(
        shape: Border(bottom: BorderSide(color: frame, width: 2)),
      ),
      chipTheme: ChipThemeData(shape: square(2, 1.5)),
      tabBarTheme: TabBarThemeData(
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: frame, width: 2),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: frame, width: 1.5),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: square(2, 2),
      ),
      popupMenuTheme: PopupMenuThemeData(shape: square(2, 2)),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          shape: WidgetStatePropertyAll(square(2, 2)),
          backgroundColor:
              WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: square(2, 1.5)),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        side: BorderSide(color: frame, width: 1.5),
      ),
      switchTheme: const SwitchThemeData(
        thumbShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
        trackShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        shape: square(EvaTokens.radius, 2),
        backgroundColor: scheme.surfaceContainerHigh,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: frame, width: 1.5),
        ),
        textStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 12,
          fontFamily: evaMonoFamily,
          fontFamilyFallback: evaFallback(fallback),
        ),
      ),
    );
  }

  static BorderSide cardEdge(bool isDark) => BorderSide(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.05),
      );

  static Color adaptAccent(Color accent, bool isDark) {
    final luminance = accent.computeLuminance();
    if (isDark && luminance < 0.06) return const Color(0xFFF2F2F2);
    if (!isDark && luminance > 0.82) return const Color(0xFF1C1C1E);
    return accent;
  }

  static SystemUiOverlayStyle systemBars(Brightness brightness) {
    final icons =
        brightness == Brightness.dark ? Brightness.light : Brightness.dark;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: brightness,
      statusBarIconBrightness: icons,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: true,
    );
  }

  static ButtonStyle _expressButton(Color foreground, {bool sharp = false}) {
    final style = ExpressType.headline.at(15, weight: 800, color: foreground);
    return ButtonStyle(
        shape: WidgetStatePropertyAll(
          sharp
              ? const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                )
              : const StadiumBorder(),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        ),
        textStyle: WidgetStatePropertyAll(
          sharp
              ? style.copyWith(
                  fontFamily: evaCondensedFamily,
                  fontFamilyFallback: evaFallback(
                    AppFont.of(ExpressType.family),
                  ),
                  letterSpacing: 0.6,
                )
              : style,
        ),
      );
  }

  static ColorScheme expressScheme(Brightness brightness, Color seed) {
    final dark = brightness == Brightness.dark;
    final accent = adaptAccent(seed, dark);
    final base = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    );

    return base.copyWith(
      primary: accent,
      onPrimary: accent.computeLuminance() > 0.179 ? Colors.black : Colors.white,
      surface: dark ? const Color(0xFF121212) : const Color(0xFFF2F2F2),
      surfaceContainerLowest:
          dark ? const Color(0xFF171717) : const Color(0xFFFFFFFF),
      surfaceContainerLow:
          dark ? const Color(0xFF1D1D1D) : const Color(0xFFF7F7F7),
      surfaceContainer:
          dark ? const Color(0xFF242424) : const Color(0xFFFFFFFF),
      surfaceContainerHigh:
          dark ? const Color(0xFF2C2C2C) : const Color(0xFFECECEC),
      surfaceContainerHighest:
          dark ? const Color(0xFF363636) : const Color(0xFFE0E0E0),
      outlineVariant: dark ? const Color(0xFF383838) : const Color(0xFFDCDCDC),
    );
  }

  static ThemeData _express(
    Brightness brightness,
    Color accent,
    ThemeColors? colors, [
    ColorTheme? theme,
  ]) {
    final isDark = brightness == Brightness.dark;
    final base = expressScheme(brightness, colors?.accent ?? accent);
    final scheme = colors == null ? base : _paint(base, colors);
    final text = ExpressType.theme(scheme.onSurface);
    final container = scheme.surfaceContainer;
    final evaTokens = _evaTokens(isDark, theme);
    final eva = evaTokens.isEva;
    final frame = evaTokens.frame;

    final themeData = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: AppFont.of(ExpressType.family),
      textTheme: text,
      visualDensity: VisualDensity.standard,
      splashFactory: NoSplash.splashFactory,
      extensions: [_tokens(isDark, colors), evaTokens],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: systemBars(brightness),
        foregroundColor: scheme.onSurface,
        titleTextStyle: ExpressType.headline.at(
          26,
          weight: 900,
          spacing: -0.4,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: container,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: eva
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EvaTokens.radius),
                side: BorderSide(color: frame, width: 2),
              )
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: phoneWidth),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(eva ? 6 : 34),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        constraints: const BoxConstraints(minWidth: 280, maxWidth: paneWidth),
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(eva ? EvaTokens.radius : 34),
        ),
        titleTextStyle: ExpressType.headline.at(
          22,
          weight: 800,
          color: scheme.onSurface,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: eva
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EvaTokens.radius),
                side: BorderSide(color: frame, width: 2),
              )
            : null,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _expressButton(scheme.onPrimary, sharp: eva),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _expressButton(scheme.primary, sharp: eva),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _expressButton(scheme.primary, sharp: eva),
      ),
      inputDecorationTheme: eva ? _evaInput(frame, evaTokens.frameSoft) : null,
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(eva ? EvaTokens.radius : 28),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: container,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        indicatorShape: eva
            ? const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(3)),
              )
            : null,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
    return eva
        ? _evaWrap(themeData, scheme, evaTokens, AppFont.of(ExpressType.family))
        : themeData;
  }

  static ThemeData _build(
    Brightness brightness,
    Color seed,
    int style,
    ColorTheme? theme,
  ) {
    final colors = theme?.of(brightness);
    if (style == 2) return _express(brightness, seed, colors, theme);
    final isDark = brightness == Brightness.dark;
    final minimal = style == 1;
    final accent = colors?.accent ?? adaptAccent(seed, isDark);
    final font = AppFont.of(minimal ? _fontFamily : classicFont);

    final base = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      onPrimary: accent.computeLuminance() > 0.179 ? Colors.black : Colors.white,
      surface: isDark
          ? (minimal ? AppPalette.paperDark : AppPalette.darkSurface)
          : (minimal ? const Color(0xFFFFFFFF) : const Color(0xFFFAFAFC)),
      surfaceContainer: isDark
          ? (minimal ? AppPalette.paperDarkCard : const Color(0xFF1A1A1A))
          : (minimal ? const Color(0xFFF6F6F8) : const Color(0xFFF4F4F8)),
      surfaceContainerHigh: isDark
          ? (minimal ? const Color(0xFF1A1A1A) : const Color(0xFF1F1F22))
          : (minimal ? const Color(0xFFEFEFF2) : const Color(0xFFEDEDF2)),
      surfaceContainerHighest: isDark
          ? (minimal ? AppPalette.paperDarkRaised : AppPalette.darkElevated)
          : (minimal ? const Color(0xFFE9E9EC) : const Color(0xFFE4E4EC)),
      outlineVariant: isDark
          ? (minimal ? const Color(0xFF272727) : AppPalette.darkBorder)
          : (minimal ? const Color(0xFFE4E4E8) : const Color(0xFFD9D9E0)),
    );
    final scheme = colors == null ? base : _paint(base, colors);

    final cardColor = colors?.card ??
        (isDark
            ? (minimal ? AppPalette.paperDarkCard : AppPalette.darkCard)
            : (minimal ? const Color(0xFFF6F6F8) : Colors.white));

    final evaTokens = _evaTokens(isDark, theme);
    final eva = evaTokens.isEva;
    final frame = evaTokens.frame;

    final themeData = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,

      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: font,
      visualDensity: VisualDensity.standard,
      splashFactory: NoSplash.splashFactory,
      extensions: [_tokens(isDark, colors), evaTokens],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: systemBars(brightness),
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: font,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: eva || minimal || isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: 0.35),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: eva
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EvaTokens.radius),
                side: BorderSide(color: frame, width: 2),
              )
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: minimal ? BorderSide.none : cardEdge(isDark),
              ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: phoneWidth),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(eva ? 6 : 28),
          ),
          side: eva ? BorderSide(color: frame, width: 2) : BorderSide.none,
        ),
      ),
      dialogTheme: DialogThemeData(
        constraints: const BoxConstraints(minWidth: 280, maxWidth: paneWidth),
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(eva ? EvaTokens.radius : 24),
          side: eva ? BorderSide(color: frame, width: 2) : BorderSide.none,
        ),
        titleTextStyle: minimal
            ? MinimalType.display(22, color: scheme.onSurface)
            : TextStyle(
                fontFamily: font,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: eva
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EvaTokens.radius),
                side: BorderSide(color: frame, width: 2),
              )
            : null,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: eva
            ? _evaButton(scheme.primary, scheme.onPrimary, fallback: font)
            : null,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: eva
            ? _evaButton(scheme.primary, scheme.primary,
                outline: true, fallback: font)
            : null,
      ),
      textButtonTheme: TextButtonThemeData(
        style: eva
            ? _evaButton(scheme.primary, scheme.primary,
                outline: true, fallback: font)
            : null,
      ),
      inputDecorationTheme: eva ? _evaInput(frame, evaTokens.frameSoft) : null,
      timePickerTheme: TimePickerThemeData(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(eva ? EvaTokens.radius : 24),
          side: eva ? BorderSide(color: frame, width: 2) : BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        indicatorShape: eva
            ? const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(3)),
              )
            : null,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
    return eva ? _evaWrap(themeData, scheme, evaTokens, font) : themeData;
  }
}
