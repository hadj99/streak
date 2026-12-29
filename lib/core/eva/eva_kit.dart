import 'package:flutter/material.dart';
import 'package:streak/app/theme/app_tokens.dart';
import 'package:streak/app/theme/eva_theme.dart';

/// Flutter ports of the EVA-UI shadcn registry blocks
/// (https://www.ff.bio/r/eva-all.json): the sync monitor (`eva-sync-block`,
/// `eva-sync-styles`), status plate (`eva-status-plate`), segmented meter
/// (`eva-meter` / `eva-level-bars`) and emergency strip (`eva-emergency`).
/// One drawing for every Eva variant — the [EvaTokens] change colour,
/// borders and weight only, exactly like the registry's `[data-fui]`
/// overrides. All telop text here is our own Latin codes (SYNC RATE,
/// NOMINAL…); localized copy stays in the caller's strings.

enum EvaTone { neutral, ok, warn, alert }

const _serif = 'serif';

/// Registry telop face (Barlow Condensed) — bundled, Latin only; the
/// second entries are system fallbacks for tests/odd platforms.
TextStyle _telop(Color color, double size, {FontWeight weight = FontWeight.w700}) =>
    TextStyle(
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: 1,
      letterSpacing: size * 0.12,
      fontFamily: evaCondensedFamily,
      fontFamilyFallback: const ['Roboto', 'Noto Sans'],
    );

/// Registry mono face (Roboto Mono) for readouts and meta lines.
TextStyle _monoStyle(Color color, double size, {FontWeight weight = FontWeight.w400}) =>
    TextStyle(
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: 1.1,
      fontFamily: evaMonoFamily,
      fontFamilyFallback: const ['monospace'],
    );

/// Registry display face (League Gothic) for monitor numerals/titles.
TextStyle _display(Color color, double size) => TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w400,
      height: 1,
      letterSpacing: size * 0.04,
      fontFamily: evaDisplayFamily,
      fontFamilyFallback: const [evaCondensedFamily, 'Roboto'],
    );

TextStyle _jpStyle(Color color, double size) => TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1,
      fontFamily: _serif,
      fontFamilyFallback: const ['Noto Serif CJK JP', 'Hiragino Mincho ProN'],
    );

Color _frameOf(BuildContext context) {
  final eva = context.eva;
  return eva.isEva ? eva.frame : context.colors.primary;
}

Color _toneColor(BuildContext context, EvaTone tone) {
  final eva = context.eva;
  return switch (tone) {
    EvaTone.neutral => context.tokens.muted,
    EvaTone.ok => context.tokens.success,
    EvaTone.warn => eva.isEva ? eva.frame : context.tokens.warning,
    EvaTone.alert => context.tokens.danger,
  };
}

/// `EvaStatusPlate`: an outlined state badge whose colour follows its tone;
/// the alert tone fills it. Registry defaults: STANDBY / NOMINAL /
/// WARNING / ALERT.
class EvaStatusPlate extends StatelessWidget {
  const EvaStatusPlate({
    super.key,
    this.tone = EvaTone.neutral,
    this.label,
    this.labelJp,
  });

  final EvaTone tone;
  final String? label;
  final String? labelJp;

  String get _defaultLabel => switch (tone) {
        EvaTone.neutral => 'STANDBY',
        EvaTone.ok => 'NOMINAL',
        EvaTone.warn => 'WARNING',
        EvaTone.alert => 'ALERT',
      };

  @override
  Widget build(BuildContext context) {
    final color = _toneColor(context, tone);
    final filled = tone == EvaTone.alert;
    final ink = filled ? context.eva.alertInk : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? color : Colors.transparent,
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label ?? _defaultLabel, style: _telop(ink, 12)),
          if (labelJp != null) const SizedBox(width: 6),
          if (labelJp != null) Text(labelJp!, style: _jpStyle(ink, 11)),
        ],
      ),
    );
  }
}

/// Small bracketed mono tag, e.g. `[ SYNC ]`.
class EvaTag extends StatelessWidget {
  const EvaTag(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? _frameOf(context);
    return Text('[ $text ]', style: _monoStyle(c, 11, weight: FontWeight.w700));
  }
}

/// Segmented level meter (`eva-meter`): hard-edged blocks that light up to
/// [value]. Colour follows the trace states of the sync monitor — mint when
/// locked, frame orange while drifting, red when out.
class EvaMeter extends StatelessWidget {
  const EvaMeter({
    super.key,
    required this.value,
    this.segments = 28,
    this.height = 12,
  });

  final double value;
  final int segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    final eva = context.eva;
    final v = value.clamp(0.0, 1.0);
    final lit = (v * segments).round();
    final filled = v >= 0.99
        ? context.tokens.success
        : v >= 0.5
            ? (eva.isEva ? context.colors.primary : context.tokens.success)
            : v > 0
                ? context.tokens.danger
                : context.colors.surfaceContainerHighest;
    final track = context.colors.surfaceContainerHighest;
    return Semantics(
      label: '${(v * 100).round()}%',
      child: Row(
        children: [
          for (var i = 0; i < segments; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Container(
                height: height,
                color: i < lit ? filled : track,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One readout cell of the sync monitor: telop key, big League-Gothic-style
/// number (monospace stand-in), mono sub-line.
class EvaReadout extends StatelessWidget {
  const EvaReadout({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.sub,
    this.labelJp,
    this.tone,
  });

  final String label;
  final String value;
  final String? unit;
  final String? sub;
  final String? labelJp;
  final EvaTone? tone;

  @override
  Widget build(BuildContext context) {
    final frame = _frameOf(context);
    final ink = tone == null
        ? context.colors.onSurface
        : _toneColor(context, tone!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: _telop(frame, 11)),
            if (labelJp != null) const SizedBox(width: 5),
            if (labelJp != null)
              Text(labelJp!, style: _jpStyle(context.tokens.muted, 10)),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: _display(ink, 44)),
            if (unit != null) const SizedBox(width: 5),
            if (unit != null)
              Text(unit!, style: _telop(context.tokens.muted, 13)),
          ],
        ),
        if (sub != null) ...[
          const SizedBox(height: 3),
          Text(sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _monoStyle(context.tokens.muted, 11)),
        ],
      ],
    );
  }
}

/// The sync monitor frame (`eu-sync`): 2px frame border, head with title
/// plate + source/meta, status plate on the right, ruled body.
class EvaPanel extends StatelessWidget {
  const EvaPanel({
    super.key,
    required this.title,
    this.titleJp,
    this.source,
    this.meta,
    this.tone = EvaTone.neutral,
    this.plateLabel,
    required this.child,
  });

  final String title;
  final String? titleJp;
  final String? source;
  final String? meta;
  final EvaTone tone;
  final String? plateLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final frame = _frameOf(context);
    final scheme = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border.all(color: frame, width: 2),
        borderRadius: BorderRadius.circular(EvaTokens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: frame, width: 2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: _display(frame, 20)),
                      if (titleJp != null) const SizedBox(width: 6),
                      if (titleJp != null)
                        Text(titleJp!, style: _jpStyle(frame, 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (source != null)
                        Text(source!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _telop(frame, 12)),
                      if (meta != null)
                        Text(meta!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _monoStyle(context.tokens.muted, 11)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                EvaStatusPlate(tone: tone, label: plateLabel),
              ],
            ),
          ),
          Container(height: 2, color: frame),
          child,
        ],
      ),
    );
  }
}

/// Sync-rate hero for the Today screen: [EvaPanel] + readouts + meter.
/// Replaces the progress ring/card when an Eva variant is active. All
/// human-readable copy arrives localized from the caller; Eva supplies
/// only the telop codes and the readouts.
class EvaSyncPanel extends StatelessWidget {
  const EvaSyncPanel({
    super.key,
    required this.dateLabel,
    required this.statusText,
    required this.done,
    required this.total,
    required this.ratio,
    this.source,
    this.streakValue,
    this.streakLabel,
    this.showMeter = true,
  });

  final String dateLabel;
  final String statusText;
  final int done;
  final int total;
  final double ratio;
  final String? source;
  final String? streakValue;
  final String? streakLabel;
  final bool showMeter;

  EvaTone get _tone {
    if (total == 0) return EvaTone.neutral;
    if (ratio >= 0.999) return EvaTone.ok;
    if (ratio >= 0.5) return EvaTone.ok;
    if (ratio > 0) return EvaTone.warn;
    return EvaTone.alert;
  }

  @override
  Widget build(BuildContext context) {
    final pct = (ratio.clamp(0.0, 1.0) * 100).round();
    return EvaPanel(
      title: 'SYNC',
      titleJp: '同期率',
      source: source ?? 'STREAK // PILOT',
      meta: dateLabel,
      tone: _tone,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: EvaReadout(
                    label: 'SYNC RATE',
                    labelJp: '同期',
                    value: '$pct',
                    unit: '%',
                    tone: _tone,
                  ),
                ),
                Expanded(
                  child: EvaReadout(
                    label: 'DONE',
                    labelJp: '完了',
                    value: '$done',
                    sub: total > 0 ? '/ $total' : null,
                  ),
                ),
                if (streakValue != null)
                  Expanded(
                    child: EvaReadout(
                      label: 'STREAK',
                      labelJp: '連続',
                      value: streakValue!,
                      sub: streakLabel,
                    ),
                  ),
              ],
            ),
            if (showMeter) ...[
              const SizedBox(height: 12),
              EvaMeter(value: ratio),
            ],
            const SizedBox(height: 10),
            Text(
              statusText,
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red emergency strip (`eva-emergency`): filled signal red with a dark
/// ink telop. Used for full-screen states such as "no habits yet".
class EvaEmergencyStrip extends StatelessWidget {
  const EvaEmergencyStrip(this.text, {super.key, this.sub});

  final String text;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final ink = context.eva.isEva ? context.eva.alertInk : scheme.onError;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: context.tokens.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: _display(ink, 19)),
          if (sub != null)
            Text(sub!, style: _monoStyle(ink.withValues(alpha: 0.8), 11)),
        ],
      ),
    );
  }
}

/// Monitor grid painted behind the app in Eva themes: hairline grid plus a
/// faint scanline every few pixels, in the frame colour.
class EvaGridPainter extends CustomPainter {
  EvaGridPainter(this.frame);

  final Color frame;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = frame.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y <= size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final scan = Paint()
      ..color = frame.withValues(alpha: 0.018)
      ..strokeWidth = 1;
    for (var y = 2.0; y <= size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), scan);
    }
  }

  @override
  bool shouldRepaint(EvaGridPainter old) => old.frame != frame;
}
