import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swm_chart/swm_chart.dart';

void main() {
  test('height fits the bar, an overhanging knob or ticks, and labels', () {
    expect(SwmScaleBarPainter(thickness: 6).preferredHeight, 6);
    // A knob of radius 5 on a 4-high bar reaches 3 past each edge.
    expect(
      SwmScaleBarPainter(thickness: 4, knob: const SwmGaugeKnob(radius: 5, color: Colors.white)).preferredHeight,
      10,
    );
    // Clipped to the bar, it takes no room.
    expect(
      SwmScaleBarPainter(
        thickness: 4,
        knob: const SwmGaugeKnob(radius: 5.6, color: Colors.white),
        clipToBar: true,
      ).preferredHeight,
      4,
    );
    expect(SwmScaleBarPainter(thickness: 4, ticks: const [0.5], tickLength: 3).preferredHeight, 10);
    final labelled = SwmScaleBarPainter(thickness: 4, labels: const ['0', '100']).preferredHeight;
    expect(labelled, greaterThan(4 + 5));
  });

  test('paints every layer and any value without throwing', () {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final value in [null, -1.0, 0.0, 0.5, 1.0, 3.0]) {
      for (final fill in [false, true]) {
        SwmScaleBarPainter(
          value: value,
          trackColor: const Color(0x14000000),
          colors: const [Color(0xFFFF3D57), Color(0xFFFFD700), Color(0xFF00C853)],
          stops: const [0, 0.5, 1],
          fillToValue: fill,
          gradientOverFill: fill,
          knob: const SwmGaugeKnob(radius: 5, color: Colors.white, borderColor: Colors.black26, borderWidth: 1),
          ticks: const [0.5],
          labels: const ['0', '25', '50', '75', '100'],
        ).paint(canvas, const Size(200, 30));
      }
      SwmScaleBarPainter(value: value, colors: const [Colors.teal]).paint(canvas, Size.zero);
    }
    recorder.endRecording().dispose();
  });

  test('repaints only when something drawn changes', () {
    SwmScaleBarPainter p([double v = 0.5]) => SwmScaleBarPainter(value: v, colors: [Colors.red, Colors.green]);
    expect(p().shouldRepaint(p()), isFalse);
    expect(p().shouldRepaint(p(0.6)), isTrue);
  });

  testWidgets('sizes itself and reads its label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            child: SwmScaleBar(
              value: 0.7,
              thickness: 4,
              colors: [Colors.red, Colors.green],
              knob: SwmGaugeKnob(radius: 5, color: Colors.white),
              semanticsLabel: 'Bullish',
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SwmScaleBar)), const Size(200, 10));
    expect(find.bySemanticsLabel('Bullish'), findsOneWidget);
  });

  group('sparkline scale and grid', () {
    test('repaints when the scale or the grid changes', () {
      final a = SwmSparklinePainter(values: const [1, 2, 3], minValue: 0, maxValue: 10);
      expect(a.shouldRepaint(SwmSparklinePainter(values: const [1, 2, 3], minValue: 0, maxValue: 10)), isFalse);
      expect(a.shouldRepaint(SwmSparklinePainter(values: const [1, 2, 3], minValue: 0, maxValue: 20)), isTrue);
      expect(
        a.shouldRepaint(SwmSparklinePainter(values: const [1, 2, 3], minValue: 0, maxValue: 10, gridLines: 5)),
        isTrue,
      );
    });

    test('paints a grid, a fixed scale and an empty scale without throwing', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (final (lo, hi) in [(0.0, 10.0), (5.0, 5.0), (10.0, 0.0), (null, 4.0)]) {
        SwmSparklinePainter(
          values: const [1, 4, 2, 8],
          minValue: lo,
          maxValue: hi,
          gridLines: 6,
        ).paint(canvas, const Size(120, 60));
      }
      recorder.endRecording().dispose();
    });
  });
}
