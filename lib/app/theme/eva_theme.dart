import 'package:flutter/material.dart';
import 'package:streak/app/theme/color_themes.dart';

/// Evangelion-UI design tokens, ported from the EVA-UI shadcn registry
/// (`eva-all.json` → `eva-sync-styles` / `eva-ui`). The web registry paints
/// one drawing for every theme and lets the theme change colour, face,
/// weight and borders only; this extension carries the same split for
/// Flutter: [frame] is the show's orange monitor frame, [band] the mint
/// lock-on band, and shapes collapse to hard corners (see `AppTheme`).
class EvaTokens extends ThemeExtension<EvaTokens> {
  const EvaTokens({
    required this.frame,
    required this.band,
    required this.isEva,
    this.variantId = '',
  });

  /// Frame orange of the original monitor (`--sy-frame`).
  final Color frame;

  /// Mint lock-on band edge (`--sy-band-edge`).
  final Color band;

  /// Whether an EVA-UI variant is active. When false every Eva widget
  /// renders as its plain counterpart (and most render nothing at all).
  final bool isEva;

  final String variantId;

  /// Hard corner radius used by Eva surfaces (registry plates are square).
  static const radius = 4.0;

  static const plain = EvaTokens(
    frame: Colors.transparent,
    band: Colors.transparent,
    isEva: false,
  );

  /// Tokens for [theme] at [brightness]. Non-Eva themes get [plain].
  factory EvaTokens.forTheme(ColorTheme? theme, Brightness brightness) {
    if (theme == null || !ColorTheme.isEva(theme.id)) return plain;
    final dark = brightness == Brightness.dark;
    final colors = theme.of(brightness);
    final frame = switch (theme.id) {
      'eva_02' => dark ? const Color(0xFFFF5A26) : const Color(0xFFC2410C),
      'eva_magi' => dark ? const Color(0xFFF08724) : const Color(0xFFC05E0E),
      _ => dark ? const Color(0xFFF08724) : const Color(0xFFB85C0E),
    };
    return EvaTokens(
      frame: frame,
      band: colors.success,
      isEva: true,
      variantId: theme.id,
    );
  }

  Color get frameSoft => frame.withValues(alpha: 0.34);

  /// Ink on a filled alert plate (`--sy-out-ink`).
  Color get alertInk => const Color(0xFF3A0603);

  @override
  EvaTokens copyWith({
    Color? frame,
    Color? band,
    bool? isEva,
    String? variantId,
  }) {
    return EvaTokens(
      frame: frame ?? this.frame,
      band: band ?? this.band,
      isEva: isEva ?? this.isEva,
      variantId: variantId ?? this.variantId,
    );
  }

  @override
  EvaTokens lerp(ThemeExtension<EvaTokens>? other, double t) {
    if (other is! EvaTokens) return this;
    return EvaTokens(
      frame: Color.lerp(frame, other.frame, t)!,
      band: Color.lerp(band, other.band, t)!,
      isEva: t < 0.5 ? isEva : other.isEva,
      variantId: t < 0.5 ? variantId : other.variantId,
    );
  }
}

extension EvaTokensX on BuildContext {
  /// Eva tokens, or [EvaTokens.plain] outside an Eva theme. Never throws,
  /// so Eva widgets are safe in tests and in the classic themes.
  EvaTokens get eva =>
      Theme.of(this).extension<EvaTokens>() ?? EvaTokens.plain;

  bool get isEvaTheme => eva.isEva;
}

/// EVA-UI type faces bundled with the app (see pubspec `fonts:`).
/// Barlow Condensed plays the registry's telop face, League Gothic its
/// display numerals, Roboto Mono the terminal meta face. All three are
/// Latin-only: [evaFallback] chains to the app style's own font so
/// Arabic/CJK/Thai glyphs still render in the familiar face.
const evaCondensedFamily = 'EvaCondensed';
const evaDisplayFamily = 'EvaDisplay';
const evaMonoFamily = 'EvaMono';

List<String> evaFallback(String? base) => [
      evaCondensedFamily,
      if (base != null) base,
    ];

/// Picker metadata for one Eva variant: codename shown in the theme sheet.
class EvaVariantInfo {
  const EvaVariantInfo(this.code, this.subtitle, this.jp);

  /// Short telop code, e.g. `EVA-01`.
  final String code;

  /// English subtitle under the theme name.
  final String subtitle;

  /// Japanese secondary label, as in the registry plates.
  final String jp;
}

const evaVariantInfo = <String, EvaVariantInfo>{
  'eva_nerv': EvaVariantInfo('EVA-01', 'NERV operations · violet + acid green', '初号機'),
  'eva_02': EvaVariantInfo('EVA-02', 'Combat colors · black / red / orange', '弐号機'),
  'eva_magi': EvaVariantInfo('MAGI', 'Original monitor · orange frame terminal', 'マギ'),
};
