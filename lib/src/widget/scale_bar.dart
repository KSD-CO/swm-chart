import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'gauge.dart';

/// A straight scale with a reading on it — the flat cousin of [SwmGauge]:
/// a sentiment strip, a buy / sell meter, a progress bar.
///
/// Layers, each optional: a [trackColor] under the whole bar; [colors] as a
/// gradient along it (the whole bar, or with [fillToValue] only up to
/// [value]); short [ticks] across it; a [knob] at [value]; [labels] spread
/// evenly underneath. It takes the width it is given; its height fits the
/// bar, the knob, the ticks and the labels.
class SwmScaleBar extends StatelessWidget {
  const SwmScaleBar({
    super.key,
    this.value,
    this.thickness = 6,
    this.radius,
    this.trackColor,
    this.colors = const [],
    this.stops,
    this.fillToValue = false,
    this.gradientOverFill = false,
    this.knob,
    this.clipToBar = false,
    this.ticks = const [],
    this.tickColor = const Color(0x4D888888),
    this.tickLength = 3,
    this.labels = const [],
    this.labelStyle = const TextStyle(fontSize: 9, color: Color(0x80888888)),
    this.labelGap = 5,
    this.semanticsLabel,
  });

  /// Where the reading sits, 0 (left) to 1 (right); clamped. Null draws no
  /// fill or knob.
  final double? value;

  /// Height of the bar.
  final double thickness;

  /// Corner radius of the bar; half its [thickness] when null.
  final double? radius;

  final Color? trackColor;

  /// The bar's gradient, left to right; one color fills it flat.
  final List<Color> colors;

  /// Where each of [colors] sits, 0 to 1; evenly spread when null.
  final List<double>? stops;

  /// Draw [colors] only from the left end up to [value].
  final bool fillToValue;

  /// With [fillToValue], stretch the gradient over the filled part instead
  /// of the whole bar.
  final bool gradientOverFill;

  final SwmGaugeKnob? knob;

  /// Clip the knob to the bar's rounded shape, so a knob taller than the
  /// bar reads as a bright patch inside it rather than a dot over it.
  final bool clipToBar;

  /// Positions, 0 to 1, of short marks across the bar (e.g. 0.5 for the
  /// neutral middle), reaching [tickLength] past each edge.
  final List<double> ticks;
  final Color tickColor;
  final double tickLength;

  /// Texts spread evenly under the bar, the first at the left end and the
  /// last at the right, kept inside the width.
  final List<String> labels;

  /// Merged over the ambient [DefaultTextStyle].
  final TextStyle labelStyle;

  /// Space between the bar and the labels.
  final double labelGap;

  /// Read by screen readers; nothing is announced when null.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final painter = SwmScaleBarPainter(
      value: value,
      thickness: thickness,
      radius: radius,
      trackColor: trackColor,
      colors: colors,
      stops: stops,
      fillToValue: fillToValue,
      gradientOverFill: gradientOverFill,
      knob: knob,
      clipToBar: clipToBar,
      ticks: ticks,
      tickColor: tickColor,
      tickLength: tickLength,
      labels: labels,
      labelStyle: DefaultTextStyle.of(context).style.merge(labelStyle),
      labelGap: labelGap,
    );
    final chart = SizedBox(
      width: double.infinity,
      height: painter.preferredHeight,
      child: CustomPaint(painter: painter),
    );
    final label = semanticsLabel;
    return label == null ? chart : Semantics(label: label, image: true, child: chart);
  }
}

/// Paints a [SwmScaleBar]; see there for the fields.
class SwmScaleBarPainter extends CustomPainter {
  SwmScaleBarPainter({
    this.value,
    this.thickness = 6,
    this.radius,
    this.trackColor,
    this.colors = const [],
    this.stops,
    this.fillToValue = false,
    this.gradientOverFill = false,
    this.knob,
    this.clipToBar = false,
    this.ticks = const [],
    this.tickColor = const Color(0x4D888888),
    this.tickLength = 3,
    this.labels = const [],
    this.labelStyle = const TextStyle(fontSize: 9, color: Color(0x80888888)),
    this.labelGap = 5,
  });

  final double? value;
  final double thickness;
  final double? radius;
  final Color? trackColor;
  final List<Color> colors;
  final List<double>? stops;
  final bool fillToValue;
  final bool gradientOverFill;
  final SwmGaugeKnob? knob;
  final bool clipToBar;
  final List<double> ticks;
  final Color tickColor;
  final double tickLength;
  final List<String> labels;
  final TextStyle labelStyle;
  final double labelGap;

  /// Room above and below the bar for the knob and the ticks.
  double get _overhang =>
      math.max(0.0, math.max(clipToBar ? 0.0 : (knob?.radius ?? 0) - thickness / 2, ticks.isEmpty ? 0.0 : tickLength));

  List<TextPainter> _labelPainters() => [
    for (final t in labels)
      TextPainter(
        text: TextSpan(text: t, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(),
  ];

  /// The height everything fits in.
  double get preferredHeight {
    final tps = _labelPainters();
    final labelH = tps.isEmpty ? 0.0 : labelGap + tps.map((t) => t.height).reduce(math.max);
    return 2 * _overhang + thickness + labelH;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final top = _overhang;
    final bar = Rect.fromLTWH(0, top, size.width, thickness);
    final corner = Radius.circular(radius ?? thickness / 2);
    final v = value?.clamp(0.0, 1.0);

    if (trackColor case final t?) canvas.drawRRect(RRect.fromRectAndRadius(bar, corner), Paint()..color = t);

    if (colors.isNotEmpty && (!fillToValue || (v != null && v > 0))) {
      final filled = fillToValue ? Rect.fromLTWH(0, top, size.width * v!, thickness) : bar;
      final paint = Paint();
      if (colors.length == 1) {
        paint.color = colors.single;
      } else {
        paint.shader = LinearGradient(
          colors: colors,
          stops: stops,
        ).createShader(fillToValue && gradientOverFill ? filled : bar);
      }
      canvas.drawRRect(RRect.fromRectAndRadius(filled, corner), paint);
    }

    if (ticks.isNotEmpty) {
      final tick = Paint()
        ..color = tickColor
        ..strokeWidth = 1;
      for (final t in ticks) {
        final x = size.width * t.clamp(0.0, 1.0);
        canvas.drawLine(Offset(x, top - tickLength), Offset(x, top + thickness + tickLength), tick);
      }
    }

    final tps = _labelPainters();
    for (var i = 0; i < tps.length; i++) {
      final frac = tps.length == 1 ? 0.0 : i / (tps.length - 1);
      final x = (frac * size.width - tps[i].width / 2).clamp(0.0, math.max(0.0, size.width - tps[i].width)).toDouble();
      tps[i].paint(canvas, Offset(x, top + thickness + _overhang + labelGap));
    }

    if (v == null) return;
    if (knob case final k?) {
      if (clipToBar) {
        canvas.save();
        canvas.clipRRect(RRect.fromRectAndRadius(bar, corner));
      }
      final r = clipToBar ? 0.0 : math.min(k.radius, size.width / 2);
      final at = Offset((size.width * v).clamp(r, size.width - r), top + thickness / 2);
      canvas.drawCircle(at, k.radius, Paint()..color = k.color);
      if (k.borderColor case final b? when k.borderWidth > 0) {
        canvas.drawCircle(
          at,
          k.radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = k.borderWidth
            ..color = b,
        );
      }
      if (clipToBar) canvas.restore();
    }
  }

  @override
  bool shouldRepaint(SwmScaleBarPainter old) =>
      old.value != value ||
      old.thickness != thickness ||
      old.radius != radius ||
      old.trackColor != trackColor ||
      !_same(old.colors, colors) ||
      !_same(old.stops ?? const [], stops ?? const []) ||
      old.fillToValue != fillToValue ||
      old.gradientOverFill != gradientOverFill ||
      old.knob?.radius != knob?.radius ||
      old.knob?.color != knob?.color ||
      old.knob?.borderColor != knob?.borderColor ||
      old.knob?.borderWidth != knob?.borderWidth ||
      old.clipToBar != clipToBar ||
      !_same(old.ticks, ticks) ||
      old.tickColor != tickColor ||
      old.tickLength != tickLength ||
      !_same(old.labels, labels) ||
      old.labelStyle != labelStyle ||
      old.labelGap != labelGap;

  static bool _same<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
