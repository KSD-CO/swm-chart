import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swm_chart/swm_chart.dart';

void main() {
  test('a half circle with a needle fits its box, pivot included', () {
    final p = SwmGaugePainter(value: 0.5, needleColor: const Color(0xFF000000), thickness: 10, pivotRadius: 5);
    final (c, r) = p.layout(const Size(200, 100));
    // Width-bound: 2r + thickness = 200 would need height r + 5 + 5 = 100,
    // so the height binds first: r + 5 (arc edge) + 5 (pivot) = 100.
    expect(r, closeTo(90, 0.01));
    expect(c.dy, closeTo(95, 0.01));
    expect(c.dx, closeTo(100, 0.01));
  });

  test('a full ring is centered and sized by its shorter side', () {
    final p = SwmGaugePainter(value: 0.3, startAngle: -math.pi / 2, sweepAngle: 2 * math.pi, thickness: 10);
    final (c, r) = p.layout(const Size(120, 80));
    expect(r, closeTo(35, 0.01));
    expect(c, const Offset(60, 40));
  });

  test('labels, a knob and padding take their room', () {
    const size = Size(200, 120);
    final bare = SwmGaugePainter(value: 0.5, thickness: 10).layout(size).$2;
    final labelled = SwmGaugePainter(value: 0.5, thickness: 10, labels: const ['0', '50', '100']).layout(size).$2;
    final knobbed = SwmGaugePainter(
      value: 0.5,
      thickness: 10,
      knob: const SwmGaugeKnob(radius: 12, color: Color(0xFFFFFFFF)),
    ).layout(size).$2;
    final padded = SwmGaugePainter(value: 0.5, thickness: 10, padding: const EdgeInsets.all(10)).layout(size).$2;
    expect(labelled, lessThan(bare));
    expect(knobbed, lessThan(bare));
    expect(padded, lessThan(bare));
  });

  test('paints every layer and any value without throwing', () {
    for (final value in [null, -1.0, 0.0, 0.37, 1.0, 2.0]) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      SwmGaugePainter(
        value: value,
        trackColor: const Color(0x22000000),
        zones: const [
          SwmGaugeZone(share: 0.25, color: Color(0xFFFF3D57)),
          SwmGaugeZone(share: 0.5, color: Color(0xFFFFD700)),
          SwmGaugeZone(share: 0.25, color: Color(0xFF00C853)),
        ],
        zoneGap: 0.02,
        otherZonesOpacity: 0.35,
        fillColor: const Color(0xFF2962FF),
        needleColor: const Color(0xFF000000),
        knob: const SwmGaugeKnob(radius: 6, color: Color(0xFFFFFFFF), borderColor: Color(0xFF000000), borderWidth: 2),
        labels: const ['0', '25', '50', '75', '100'],
      ).paint(canvas, const Size(220, 120));
      SwmGaugePainter(
        value: value,
        startAngle: math.pi * 0.75,
        sweepAngle: math.pi * 1.5,
        gradient: const [Color(0xFFFF4D4F), Color(0xFF2962FF)],
      ).paint(canvas, const Size(60, 60));
      SwmGaugePainter(value: value).paint(canvas, Size.zero);
      recorder.endRecording().dispose();
    }
  });

  test('repaints only when something drawn changes', () {
    SwmGaugePainter p({double v = 0.5, List<SwmGaugeZone> zones = const []}) => SwmGaugePainter(value: v, zones: zones);
    expect(p().shouldRepaint(p()), isFalse);
    expect(p().shouldRepaint(p(v: 0.6)), isTrue);
    expect(
      p(zones: [const SwmGaugeZone(share: 1, color: Color(0xFF000000))])
          .shouldRepaint(p(zones: [const SwmGaugeZone(share: 1, color: Color(0xFF000000))])),
      isFalse,
    );
  });

  testWidgets('shows its child and its label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: SwmGauge(
              value: 0.4,
              startAngle: -math.pi / 2,
              sweepAngle: 2 * math.pi,
              fillColor: Color(0xFF26A69A),
              semanticsLabel: 'Score 40',
              child: Center(child: Text('40')),
            ),
          ),
        ),
      ),
    );
    expect(find.text('40'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Score 40')), findsOneWidget);
  });
}
