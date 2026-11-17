import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// One colored stretch of a [SwmGauge]'s arc: [share] of the whole sweep.
class SwmGaugeZone {
  const SwmGaugeZone({required this.share, required this.color});

  final double share;
  final Color color;
}

/// A round marker on a [SwmGauge]'s arc at its value.
class SwmGaugeKnob {
  const SwmGaugeKnob({required this.radius, required this.color, this.borderColor, this.borderWidth = 0});

  final double radius;
  final Color color;

  /// A ring around the knob, [borderWidth] wide; none when null.
  final Color? borderColor;
  final double borderWidth;
}

/// An arc gauge for a reading between two ends — a sentiment score, a risk
/// level, a progress ring. The arc runs clockwise from [startAngle] through
/// [sweepAngle] (radians, 0 at 3 o'clock): a half circle opening down by
/// default, a full ring with `startAngle: -pi / 2, sweepAngle: 2 * pi`.
///
/// Layers, bottom to top, each optional: a [trackColor] under the whole
/// arc; colored [zones] (or one [gradient]) along it; a [fillColor] arc
/// from the start up to [value]; [labels] spread evenly outside the arc; a
/// needle from the center to [value]; a [knob] on the arc at [value].
///
/// The arc is sized to fit the box, with room for its thickness, the knob,
/// the labels and the needle's pivot, inside [padding]. [child] is painted
/// over it — a figure in the middle of a ring, for example.
class SwmGauge extends StatelessWidget {
  const SwmGauge({
    super.key,
    this.value,
    this.startAngle = math.pi,
    this.sweepAngle = math.pi,
    this.thickness = 12,
    this.strokeCap = StrokeCap.round,
    this.trackColor,
    this.zones = const [],
    this.zoneGap = 0,
    this.otherZonesOpacity,
    this.gradient,
    this.fillColor,
    this.needleColor,
    this.needleWidth = 3,
    this.pivotRadius = 5,
    this.knob,
    this.labels = const [],
    this.labelStyle = const TextStyle(fontSize: 10, color: Color(0x99888888)),
    this.labelGap = 12,
    this.padding = EdgeInsets.zero,
    this.child,
    this.semanticsLabel,
  });

  /// Where the reading sits, 0 (start) to 1 (end); clamped. Null draws no
  /// fill, needle or knob.
  final double? value;

  final double startAngle;
  final double sweepAngle;

  /// Width of the arc.
  final double thickness;
  final StrokeCap strokeCap;

  /// The arc's background, under everything else.
  final Color? trackColor;

  /// Colored stretches along the arc, in order from the start.
  final List<SwmGaugeZone> zones;

  /// Space between [zones], in radians.
  final double zoneGap;

  /// When set, every zone but the one [value] falls in is drawn at this
  /// opacity, so the reading's own zone stands out.
  final double? otherZonesOpacity;

  /// Colors spread evenly along the whole arc, start to end.
  final List<Color>? gradient;

  /// The arc from the start to [value].
  final Color? fillColor;

  /// A needle from the center to [value], with a round pivot; none when
  /// null.
  final Color? needleColor;
  final double needleWidth;
  final double pivotRadius;

  final SwmGaugeKnob? knob;

  /// Texts spread evenly around the outside of the arc, the first at the
  /// start and the last at the end (e.g. '0', '50', '100').
  final List<String> labels;

  /// Merged over the ambient [DefaultTextStyle], so the labels take the
  /// app's font.
  final TextStyle labelStyle;

  /// Space between the arc's outer edge and the labels' centers.
  final double labelGap;

  final EdgeInsets padding;
  final Widget? child;

  /// Read by screen readers; nothing is announced when null.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final chart = CustomPaint(
      painter: SwmGaugePainter(
        value: value,
        startAngle: startAngle,
        sweepAngle: sweepAngle,
        thickness: thickness,
        strokeCap: strokeCap,
        trackColor: trackColor,
        zones: zones,
        zoneGap: zoneGap,
        otherZonesOpacity: otherZonesOpacity,
        gradient: gradient,
        fillColor: fillColor,
        needleColor: needleColor,
        needleWidth: needleWidth,
        pivotRadius: pivotRadius,
        knob: knob,
        labels: labels,
        labelStyle: DefaultTextStyle.of(context).style.merge(labelStyle),
        labelGap: labelGap,
        padding: padding,
      ),
      child: child,
    );
    final label = semanticsLabel;
    return label == null ? chart : Semantics(label: label, image: true, child: chart);
  }
}

/// Paints a [SwmGauge]; see there for the fields.
class SwmGaugePainter extends CustomPainter {
  SwmGaugePainter({
    this.value,
    this.startAngle = math.pi,
    this.sweepAngle = math.pi,
    this.thickness = 12,
    this.strokeCap = StrokeCap.round,
    this.trackColor,
    this.zones = const [],
    this.zoneGap = 0,
    this.otherZonesOpacity,
    this.gradient,
    this.fillColor,
    this.needleColor,
    this.needleWidth = 3,
    this.pivotRadius = 5,
    this.knob,
    this.labels = const [],
    this.labelStyle = const TextStyle(fontSize: 10, color: Color(0x99888888)),
    this.labelGap = 12,
    this.padding = EdgeInsets.zero,
  });

  final double? value;
  final double startAngle;
  final double sweepAngle;
  final double thickness;
  final StrokeCap strokeCap;
  final Color? trackColor;
  final List<SwmGaugeZone> zones;
  final double zoneGap;
  final double? otherZonesOpacity;
  final List<Color>? gradient;
  final Color? fillColor;
  final Color? needleColor;
  final double needleWidth;
  final double pivotRadius;
  final SwmGaugeKnob? knob;
  final List<String> labels;
  final TextStyle labelStyle;
  final double labelGap;
  final EdgeInsets padding;

  double get _v => (value ?? 0).clamp(0.0, 1.0);

  double _labelAngle(int i) => startAngle + (labels.length == 1 ? 0 : sweepAngle * i / (labels.length - 1));

  List<TextPainter> _labelPainters() => [
    for (final t in labels)
      TextPainter(
        text: TextSpan(text: t, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(),
  ];

  /// The arc's center and radius in a box of [size]: the largest radius
  /// at which the arc, knob, labels and pivot all fit inside [padding].
  (Offset, double) layout(Size size) => _layout(size, _labelPainters());

  (Offset, double) _layout(Size size, List<TextPainter> tps) {
    final box = padding.deflateRect(Offset.zero & size);
    // Everything drawn sits at center + r·u + k·u ± (hx, hy): a direction
    // u, a fixed push k beyond the radius, and a half size.
    final parts = <(Offset, double, double, double)>[];
    final edge = math.max(thickness / 2, knob?.radius ?? 0);
    final angles = <double>[startAngle, startAngle + sweepAngle];
    for (var q = (startAngle / (math.pi / 2)).ceil(); q * math.pi / 2 < startAngle + sweepAngle; q++) {
      angles.add(q * math.pi / 2);
    }
    for (final a in angles) {
      parts.add((Offset(math.cos(a), math.sin(a)), 0, edge, edge));
    }
    for (var i = 0; i < tps.length; i++) {
      final a = _labelAngle(i);
      parts.add((Offset(math.cos(a), math.sin(a)), thickness / 2 + labelGap, tps[i].width / 2, tps[i].height / 2));
    }
    if (needleColor != null) parts.add((Offset.zero, 0, pivotRadius, pivotRadius));

    (double, double, double, double) extent(double r) {
      var minX = double.infinity, maxX = -double.infinity, minY = double.infinity, maxY = -double.infinity;
      for (final (u, k, hx, hy) in parts) {
        final x = u.dx * (r + k), y = u.dy * (r + k);
        minX = math.min(minX, x - hx);
        maxX = math.max(maxX, x + hx);
        minY = math.min(minY, y - hy);
        maxY = math.max(maxY, y + hy);
      }
      return (minX, maxX, minY, maxY);
    }

    bool fits(double r) {
      final (minX, maxX, minY, maxY) = extent(r);
      return maxX - minX <= box.width && maxY - minY <= box.height;
    }

    var lo = 0.0, hi = math.max(box.width, box.height);
    for (var i = 0; i < 40; i++) {
      final mid = (lo + hi) / 2;
      if (fits(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final (minX, maxX, minY, maxY) = extent(lo);
    final center = box.center - Offset((minX + maxX) / 2, (minY + maxY) / 2);
    return (center, lo);
  }

  Paint _stroke() => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = thickness
    ..strokeCap = strokeCap;

  @override
  void paint(Canvas canvas, Size size) {
    final tps = _labelPainters();
    final (c, r) = _layout(size, tps);
    if (r <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    final full = sweepAngle.abs() >= 2 * math.pi - 1e-9;
    void arc(double from, double sweep, Paint p) {
      if (sweep <= 0) return;
      if (full && sweep >= 2 * math.pi - 1e-9) {
        canvas.drawCircle(c, r, p);
      } else {
        canvas.drawArc(rect, from, sweep, false, p);
      }
    }

    if (trackColor case final t?) arc(startAngle, sweepAngle, _stroke()..color = t);

    if (zones.isNotEmpty) {
      final total = zones.fold(0.0, (a, z) => a + z.share);
      var a = startAngle;
      for (final z in zones) {
        final sweep = total <= 0 ? 0.0 : sweepAngle * z.share / total;
        final holds = value != null && _v * sweepAngle >= a - startAngle && _v * sweepAngle <= a - startAngle + sweep;
        final dim = otherZonesOpacity;
        final color = dim != null && !holds ? z.color.withValues(alpha: z.color.a * dim) : z.color;
        arc(a + zoneGap / 2, sweep - zoneGap, _stroke()..color = color);
        a += sweep;
      }
    } else if (gradient case final g? when g.length >= 2) {
      final margin = math.max(0.0, 2 * math.pi - sweepAngle) / 2;
      arc(
        startAngle,
        sweepAngle,
        _stroke()
          // Laid out from the middle of the arc's open side and rotated
          // into place: a sweep past 2π (or a start below 0) would wrap
          // and paint the end in the first color, and the round caps
          // poking past each end keep their own end's color.
          ..shader = SweepGradient(
            startAngle: margin,
            endAngle: margin + sweepAngle,
            colors: g,
            tileMode: TileMode.clamp,
            transform: GradientRotation(startAngle - margin),
          ).createShader(rect),
      );
    }

    if (value != null) {
      if (fillColor case final f?) arc(startAngle, sweepAngle * _v, _stroke()..color = f);
    }

    for (var i = 0; i < tps.length; i++) {
      final a = _labelAngle(i);
      final at = c + Offset(math.cos(a), math.sin(a)) * (r + thickness / 2 + labelGap);
      tps[i].paint(canvas, at - Offset(tps[i].width / 2, tps[i].height / 2));
    }

    if (value == null) return;
    final a = startAngle + sweepAngle * _v;
    final u = Offset(math.cos(a), math.sin(a));
    if (needleColor case final n?) {
      canvas.drawLine(
        c,
        c + u * (r - 2),
        Paint()
          ..color = n
          ..strokeWidth = needleWidth
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(c, pivotRadius, Paint()..color = n);
    }
    if (knob case final k?) {
      final at = c + u * r;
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
    }
  }

  @override
  bool shouldRepaint(SwmGaugePainter old) =>
      old.value != value ||
      old.startAngle != startAngle ||
      old.sweepAngle != sweepAngle ||
      old.thickness != thickness ||
      old.strokeCap != strokeCap ||
      old.trackColor != trackColor ||
      !_same(old.zones, zones, (a, b) => a.share == b.share && a.color == b.color) ||
      old.zoneGap != zoneGap ||
      old.otherZonesOpacity != otherZonesOpacity ||
      !_same(old.gradient ?? const [], gradient ?? const [], (a, b) => a == b) ||
      old.fillColor != fillColor ||
      old.needleColor != needleColor ||
      old.needleWidth != needleWidth ||
      old.pivotRadius != pivotRadius ||
      old.knob?.radius != knob?.radius ||
      old.knob?.color != knob?.color ||
      old.knob?.borderColor != knob?.borderColor ||
      old.knob?.borderWidth != knob?.borderWidth ||
      !_same(old.labels, labels, (a, b) => a == b) ||
      old.labelStyle != labelStyle ||
      old.labelGap != labelGap ||
      old.padding != padding;

  static bool _same<T>(List<T> a, List<T> b, bool Function(T, T) eq) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!eq(a[i], b[i])) return false;
    }
    return true;
  }
}
