import 'package:flutter_test/flutter_test.dart';
import 'package:swm_chart/swm_chart.dart';

List<TaPoint> _bars(List<double> closes, {List<double>? volumes}) => [
  for (var i = 0; i < closes.length; i++)
    TaPoint(
      date: DateTime(2026, 1, 1).add(Duration(days: i)),
      open: closes[i],
      high: closes[i] * 1.01,
      low: closes[i] * 0.99,
      close: closes[i],
      volume: volumes?[i],
    ),
];

/// A sharp fall to a first low (RSI deep), a bounce, then a slow, choppy
/// slide to a slightly lower second low (RSI higher), and a bounce off it.
List<double> _bullishDivergence() {
  final c = <double>[for (var i = 0; i < 30; i++) 100 + (i.isEven ? 0.5 : -0.5)];
  for (var i = 1; i <= 10; i++) {
    c.add(100 - 2.0 * i); // … 80
  }
  for (var i = 1; i <= 6; i++) {
    c.add(80 + 1.5 * i); // … 89
  }
  var v = 89.0;
  for (var i = 0; i < 10; i++) {
    v += i.isEven ? -2.4 : 0.6; // slides to 80
    c.add(v);
  }
  c.add(v - 1); // the second low, 1.25% under the first
  for (var i = 1; i <= 5; i++) {
    c.add(v - 1 + 0.8 * i);
  }
  return c;
}

void main() {
  group('latest readings', () {
    final up = _bars([for (var i = 0; i < 30; i++) 100.0 + i]);

    test('percentFromSma, returnPercent, percentFromHigh / Low', () {
      // SMA(10) of 120…129 is 124.5; the last close is 129.
      expect(Ta.percentFromSma(up, 10), closeTo((129 - 124.5) / 124.5 * 100, 1e-9));
      expect(Ta.returnPercent(up, 9), closeTo((129 - 120) / 120 * 100, 1e-9));
      // Longer than the series: from the first bar.
      expect(Ta.returnPercent(up, 500), closeTo(29, 1e-9));
      expect(Ta.percentFromHigh(up), closeTo((129 - 129 * 1.01) / (129 * 1.01) * 100, 1e-9));
      expect(Ta.percentFromLow(up, window: 5), closeTo((129 - 125 * 0.99) / (125 * 0.99) * 100, 1e-9));
      expect(Ta.percentFromSma(up, 100), isNull);
    });

    test('rsiLast and atrPercent', () {
      expect(Ta.rsiLast(up), 100);
      expect(Ta.atrPercent(up), isNotNull);
      expect(Ta.atrPercent(up)!, greaterThan(0));
      expect(Ta.rsiLast(const []), isNull);
    });

    test('maxDrawdownPercent and annualizedVolatility', () {
      final dip = _bars([100, 120, 90, 110, 60, 130]);
      expect(Ta.maxDrawdownPercent(dip), closeTo(-50, 1e-9));
      expect(Ta.maxDrawdownPercent(up), 0);
      // Alternating ±1%: sample sd of the returns, scaled by √252.
      final zig = _bars([for (var i = 0; i < 50; i++) 100.0 * (i.isEven ? 1 : 1.01)]);
      final v = Ta.annualizedVolatility(zig)!;
      expect(v, greaterThan(10));
      expect(Ta.annualizedVolatility(zig, periodsPerYear: 52), lessThan(v));
    });

    test('volumeRatio: the last bar against the window before it', () {
      final pts = _bars(
        [for (var i = 0; i < 25; i++) 100.0],
        volumes: [for (var i = 0; i < 25; i++) i == 24 ? 300.0 : 100.0],
      );
      expect(Ta.volumeRatio(pts), closeTo(3, 1e-9));
      expect(Ta.volumeRatio(up), isNull); // no volume
    });

    test('crossedAbove / crossedBelow within the last bars only', () {
      final fast = <double?>[null, 1, 2, 3, 6, 7];
      final slow = <double?>[null, 4, 4, 4, 4, 4];
      expect(Ta.crossedAbove(fast, slow), isTrue);
      expect(Ta.crossedBelow(fast, slow), isFalse);
      // The cross is 2 bars back: outside a 1-bar window.
      expect(Ta.crossedAbove(fast, slow, within: 1), isFalse);
      expect(Ta.crossedBelow(slow, fast), isTrue);
    });
  });

  group('RSI divergence at the last bar', () {
    test('holds while the price stays above the second low', () {
      expect(Ta.rsiBullishDivergence(_bars(_bullishDivergence())), isTrue);
    });

    test('a close below the second low ends it', () {
      final c = _bullishDivergence();
      final low = c.reduce((a, b) => a < b ? a : b);
      expect(Ta.rsiBullishDivergence(_bars([...c, low - 0.5])), isFalse);
    });

    test('bearish: a close above the second high ends it', () {
      // Mirrored as a ratio, so the second high clears the first by >1% too.
      final c = [for (final v in _bullishDivergence()) 10000 / v];
      expect(Ta.rsiBearishDivergence(_bars(c)), isTrue);
      final high = c.reduce((a, b) => a > b ? a : b);
      expect(Ta.rsiBearishDivergence(_bars([...c, high + 0.5])), isFalse);
    });
  });
}
