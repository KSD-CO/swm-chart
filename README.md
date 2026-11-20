# Stock World Monitor Charts

[![pub package](https://img.shields.io/pub/v/swm_chart.svg)](https://pub.dev/packages/swm_chart)
[![CI](https://github.com/KSD-CO/swm-chart/actions/workflows/ci.yml/badge.svg)](https://github.com/KSD-CO/swm-chart/actions/workflows/ci.yml)

**Stock World Monitor Charts** (`swm_chart`), by
[Stock World Monitor](https://stockworldmonitor.com/), are high-performance financial
charts for Flutter. The package is a native Dart port of
[TradingView Lightweight Charts™](https://github.com/tradingview/lightweight-charts) (based on v5.2.1),
with indicators, technical analysis, drawing tools and trading lines on top.

There is no WebView. Everything is drawn with `CustomPainter`, and the
model/renderer architecture mirrors upstream. Candles, columns and grid lines
are drawn in device pixels, the same way upstream draws in bitmap
coordinates, so they stay sharp.

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/pro_chart.png" width="220" alt="SwmProChart: top bar, drawing toolbar, indicators, a long position and anchored VWAP">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/indicators.png" width="220" alt="Bollinger, EMA, RSI and MACD with a legend">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/analysis.png" width="220" alt="ZigZag, Elliott count, auto trendlines, support and resistance">
</p>

Each feature below has its own screenshot, all taken from the [example app](#example-app).

## Contents

- [Installation](#installation)
- [Quick start](#quick-start)
- [Features](#features)
- Guide
  - [Pro chart: a ready-made trading screen](#pro-chart-a-ready-made-trading-screen)
  - [Making the pro chart your own](#making-the-pro-chart-your-own)
  - [Saving and restoring a chart](#saving-and-restoring-a-chart)
  - [Series, panes and scales](#series-panes-and-scales)
  - [Indicators](#indicators)
  - [Technical analysis without a chart](#technical-analysis-without-a-chart)
  - [Legend and tooltip](#legend-and-tooltip)
  - [Drawing tools](#drawing-tools)
  - [Orders, positions and alerts](#orders-positions-and-alerts)
  - [Overlays](#overlays)
  - [Volume profile](#volume-profile)
  - [Forecast fan](#forecast-fan)
  - [Chart types and timeframes](#chart-types-and-timeframes)
  - [Compare symbols](#compare-symbols)
  - [Several charts in step](#several-charts-in-step)
  - [Sparklines, donuts and gauges](#sparklines-donuts-and-gauges)
  - [Order book depth](#order-book-depth)
  - [Custom series and primitives](#custom-series-and-primitives)
- [Interaction](#interaction)
- [Performance](#performance)
- [Example app](#example-app)
- [Notes](#notes)
- [License & attribution](#license--attribution)

## Installation

```yaml
dependencies:
  swm_chart: ^0.21.0
```

```dart
import 'package:swm_chart/swm_chart.dart';
```

Requires Flutter 3.47 or newer. Runs on iOS, Android, macOS, Windows, Linux
and the web.

## Quick start

```dart
final chart = ChartController(
  options: const ChartOptions(timeScale: TimeScaleOptions(timeVisible: true)),
);

final candles = chart.addCandlestickSeries();
candles.setData([
  CandlestickData(time: 1704067200, open: 100, high: 105, low: 98, close: 103),
  WhitespaceData(time: 1704153600), // a gap
  // ... time is a UTC timestamp in seconds, strictly ascending
]);

// realtime
candles.update(CandlestickData(time: 1704153600, open: 103, high: 104, low: 101, close: 102));

// or hand over the whole list on every rebuild: a tick on the last bar
// (or one new bar) becomes an update, anything else a setData
candles.syncData(bars);

// widget, needs bounded constraints
Expanded(child: SwmChart(controller: chart));

// later
chart.dispose();
```

The API names follow upstream (`addCandlestickSeries`, `setData`, `update`,
`timeScale().fitContent()`, `scrollToRealTime()`, `subscribeCrosshairMove`, …),
so the [upstream docs](https://tradingview.github.io/lightweight-charts/) still apply.

## Features

Everything in Lightweight Charts v5.2.1 that applies to Flutter is ported:

| Area | |
|---|---|
| Series: Candlestick, Bar, Line, Area, Baseline, Histogram, **custom series** | ✅ |
| Whitespace data, line types (simple, stepped, curved monotone) | ✅ |
| Chart types: time (`ChartController()`), **yield curve** (`.yieldCurve`), **options/price axis** (`.options`) | ✅ |
| Multiple panes: stretch factors, draggable separators, add/remove/swap/move, `addDefaultPane` | ✅ |
| Price scales: left, right, overlays (`overlayPriceScales`); normal, log, percentage, indexed-to-100; edge tick marks, ticks | ✅ |
| Time scale: bar spacing, right offset (bars or pixels), fix edges, lock range on resize, uniform distribution, ignore whitespace, conflation | ✅ |
| Crosshair: normal / magnet / magnet OHLC / hidden, per pane, `setCrosshairPosition`, tracking mode | ✅ |
| Last value labels, price line source, custom price lines, base line, last price animation | ✅ |
| Hit testing: `hoveredSeries` / `hoveredObjectId`, `hoveredSeriesOnTop` | ✅ |
| Plugins: primitives API, series markers, up/down markers, text & image watermarks | ✅ |
| Localization: locale, date format, month names, price/percentage/tick mark formatters | ✅ |
| Events: crosshair move, click, double click, visible logical/time range, size, data changed | ✅ |
| Gestures: pan + kinetic, pinch, long-press crosshair, axis drag, double-tap reset, mouse wheel — each switchable like `handleScroll` / `handleScale` | ✅ |
| Desktop / web: crosshair follows the mouse, resize cursors on axes and separators, primitive `cursor` | ✅ |
| Accessibility: `Semantics` label and a summary of the last values | ✅ |
| Attribution logo (opt-in), `takeScreenshot` | ✅ |

Not applicable in Flutter: `autoSize`/`resize`/`width`/`height` (the widget
takes its parent's size), `chartElement`, `colorSpace`, `colorParsers`.

Beyond upstream:

| Area | |
|---|---|
| **Pro chart**: a ready-made screen — top bar (interval, chart type, indicator picker and settings, undo, scales), drawing toolbar, style bar for the selected drawing | ✅ |
| **Save / restore the whole chart** as JSON: chart type, scale, indicators with their inputs and styles, drawings, trading lines; indicator templates | ✅ |
| **73 indicators**, one line each: moving averages, bands and stops, momentum, trend, volume, volatility ([list](#indicators)) | ✅ |
| **Technical analysis** (`Ta`): every indicator as a plain function, plus ZigZag, Elliott waves, support / resistance, chart and candlestick patterns, auto trendlines, divergences, Williams fractals, Fibonacci, pivot points, regression channel, volume profile | ✅ |
| **Legend & tooltip** following the crosshair | ✅ |
| **Drawing tools** (51): lines, trend angle, info line, channels, pitchforks, Fibonacci retracement / extension / fan / arcs / time zones, Gann fan, harmonic, head and shoulders and Elliott patterns, sine and cyclic lines, time cycles, long / short position, anchored VWAP, fixed-range and anchored volume profiles, regression trend, ranges, shapes, highlighter, callouts, price labels, flags and emoji; an editor with undo / redo, duplicate, lock, magnet | ✅ |
| **Trading lines**: draggable orders, TP / SL, positions with P&L, price alerts | ✅ |
| **Overlays**: band fill, price levels, **volume profile** (value area, per session), **forecast fan** | ✅ |
| **Chart types & timeframes**: Heikin-Ashi, Renko, line break, range bars; resample to minutes … months | ✅ |
| **Compare symbols** on a percentage scale | ✅ |
| **Crosshair sync** across charts, symbols and intervals | ✅ |
| **Sparklines** and **donut charts** for lists and dashboards | ✅ |

## Pro chart: a ready-made trading screen

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/pro_chart.png" width="200" alt="SwmProChart with indicators, a long position, anchored VWAP and an alert">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/pro_drawing_tools.png" width="200" alt="The drawing toolbar's forecasting and measuring tools">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/pro_style_bar.png" width="200" alt="The style bar of a selected long position">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/pro_indicators.png" width="200" alt="Indicator picker: on the chart, and the catalog to add from">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/pro_indicator_settings.png" width="200" alt="Indicator settings: inputs and line styles">
</p>

`SwmProChart` is the whole trading screen in one widget, around a
`ProChartController`:

- **Top bar**: the symbol, the interval, the chart type (candles, hollow
  candles, bars, line, area, baseline, Heikin-Ashi, and the built charts:
  Renko, line break, range bars, point & figure, Kagi), the indicator
  picker, undo / redo, bar replay, and log / percent scale and volume.
- **Drawing toolbar** on the left, tools in groups, plus magnet (snap to
  OHLC), keep drawing, hide and remove all — or, with
  `toolbarMode: DrawingToolbarMode.floating`, behind a pencil button over
  the chart, which then keeps the full width.
- **Style bar** over the selected drawing: color, width, line style, text,
  lock, duplicate, delete — each change can be undone — and *save as
  default style*, which new drawings of that kind then take.
- **Bar replay**: pick a past bar, then step or play the rest of the
  history in at 1x, 3x or 10x, as if it were live; new bars wait until
  the replay ends.
- **Keys** on a desktop or the web: Esc, Delete / Backspace, Ctrl/⌘+Z,
  Ctrl/⌘+Shift+Z, Ctrl+Y and, while replaying, Space and →.
- **Indicator picker**: the indicators on the chart (show / hide, settings,
  remove) and all 73 to add, searchable — the same one as often as you
  like (RSI 9 next to RSI 14, a stack of moving averages). **Settings**:
  inputs and the color, width and visibility of each line.
- **Chart display** (in the settings menu): grid lines, the symbol in the
  background, and the crosshair's line style, color and width.

```dart
final pro = ProChartController(symbol: 'BTC/USD', interval: '1h');
pro.setData(bars, volumes: volumes);
pro.addIndicator(IndicatorCatalog.byId('ema')!, values: {'period': 50});

SwmProChart(
  controller: pro,
  intervals: const ['15m', '1h', '4h', '1D'],
  onIntervalChanged: (i) async => pro.setData(await api.bars('BTC/USD', i)),
  actions: [IconButton(icon: const Icon(Icons.save), onPressed: save)],
)

pro.update(tick); // realtime: price, volume, Heikin-Ashi and indicators

pro.type = ProChartType.renko; // brick size from the ATR, or:
pro.brickSize = 50;            // also the box of point & figure, range bars and Kagi

pro.startReplay(bars.length - 200); // or pickReplayStart() for a tap
pro.playReplay();                    // replayStep(), pauseReplay(), stopReplay()

final styles = pro.saveDefaultStyles(); // keep across symbols; restoreDefaultStyles(styles)
```

The parts are widgets of their own (`ProChartTopBar`, `DrawingToolbar`,
`DrawingStyleBar`, `IndicatorPicker`, `showIndicatorSettings`) to lay out
differently, and `DrawingTools.groups` / `IndicatorCatalog.all` are plain
lists to build your own.

## Making the pro chart your own

**Your language.** Every label, tooltip and message is in
`ProChartStrings` (English by default). Fill it from your app's
localizations; the function fields name the catalog's indicators, groups
and inputs, the drawing tools and the chart types. The sheets and dialogs
the screen opens use the same words, and the indicator search matches the
translated names.

```dart
SwmProChart(
  controller: pro,
  strings: ProChartStrings(
    indicators: l10n.indicators,
    undo: l10n.undo,
    searchIndicators: l10n.searchIndicators,
    indicatorTitle: (spec) => l10n.indicatorName(spec.id) ?? spec.title,
    groupName: (group) => l10n.indicatorGroup(group.name),
    toolLabel: (tool) => l10n.drawingTool(tool.id),
  ),
)
```

Using the parts on their own (`ProChartTopBar`, `DrawingToolbar`…), put a
`ProChartStringsScope` above them.

**Your indicators.** Register an `IndicatorSpec`: the picker lists it
(under `IndicatorGroup.custom`, or any group), it can be added, set and
removed like the built-in ones, and saved charts bring it back by its id.

```dart
IndicatorCatalog.register(IndicatorSpec(
  id: 'myTrend',
  title: 'My Trend',
  group: IndicatorGroup.custom,
  params: const [IndicatorParam('period', 'Length', 60)],
  create: (v) => MyTrend(v['period']!.round()), // any Indicator
));
```

**Your drawing tools.** Add a `DrawingToolGroup` to the toolbar and the
drawing's `DrawingKind` to the controller, so saving, restoring and
duplicating know it.

```dart
final pro = ProChartController(drawingKinds: [zoneKind]);

SwmProChart(
  controller: pro,
  toolGroups: [
    ...DrawingTools.groups,
    DrawingToolGroup('Zones', [
      DrawingToolSpec(
        id: 'zone',
        label: 'Zone',
        icon: Icons.crop_square,
        create: (_, id, anchors) => ZoneDrawing(id: id, anchors: anchors),
      ),
    ]),
  ],
)
```

**Its look.** `crosshairStyle`, `crosshairColor`, `crosshairWidth`,
`showGrid` and `showWatermark` on the controller (or the Chart display
sheet, `showChartDisplaySheet`); they're part of `saveState`.

## Saving and restoring a chart

```dart
final saved = jsonEncode(pro.saveState());
// later, after setData:
pro.restoreState(jsonDecode(saved));

// indicators only, as a template for other symbols
final template = pro.saveIndicators();
other.restoreIndicators(template);
```

The state holds the chart type, price scale mode, volume, symbol, interval,
each indicator (its catalog id, inputs, line styles, visibility), the
drawings (anchored by time), the trading lines and the display settings
(crosshair, grid, watermark) — not the bars.

## Series, panes and scales

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/trading_light.png" width="220" alt="Candles with volume, SMA, an RSI pane, markers and the crosshair">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/trading_dark.png" width="220" alt="Dark theme">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/area_dark.png" width="220" alt="Area series">
</p>

```dart
// volume on its own scale at the bottom of the pane
final volume = chart.addHistogramSeries(const HistogramSeriesOptions(
  priceScaleId: 'volume',
  priceFormat: PriceFormat.volume(),
));
chart.priceScale('volume').applyOptions(
  const PriceScaleOptions(scaleMargins: ScaleMargins(top: 0.8, bottom: 0)),
);

// RSI in a second pane with 70/30 lines
final rsi = chart.addLineSeries(const LineSeriesOptions(color: Colors.purple), 1);
rsi.createPriceLine(const PriceLineOptions(price: 70, lineStyle: LineStyle.dashed));
rsi.createPriceLine(const PriceLineOptions(price: 30, lineStyle: LineStyle.dashed));
chart.panes()[0].setStretchFactor(3);

// markers
final markers = createSeriesMarkers(candles, [
  SeriesMarker(time: t, position: SeriesMarkerPosition.belowBar,
      shape: SeriesMarkerShape.arrowUp, color: Colors.green, text: 'Buy'),
]);

// watermark
createTextWatermark(chart.panes()[0],
    const TextWatermarkOptions(lines: [TextWatermarkLine(text: 'SWM Chart')]));

// log / percentage scale
chart.priceScale().applyOptions(const PriceScaleOptions(mode: PriceScaleMode.logarithmic));

// load more history when the user scrolls near the first bar
chart.timeScale().subscribeVisibleLogicalRangeChange((range) {
  if (range != null && range.from < 20) { /* fetch older bars, then setData */ }
});
```

Yield curves and options chains:

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/yield_curve.png" width="240" alt="Yield curve with a months axis">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/options_chain.png" width="240" alt="Options chain on a strike axis">
</p>

```dart
final yields = ChartController.yieldCurve(); // time = months
yields.addLineSeries().setData([LineData(time: 3, value: 5.4), LineData(time: 120, value: 4.3)]);

final chain = ChartController.options(precision: 0); // time = strike price
```

## Indicators

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/indicators.png" width="240" alt="Bollinger, EMA, RSI and MACD panes with a legend">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/trend_tooltip.png" width="240" alt="Supertrend, HMA, ADX and Stoch RSI">
</p>

```dart
chart.addIndicator(Bollinger(), source: candles);          // over the candles
chart.addIndicator(Ema(50), source: candles);
final rsi = chart.addIndicator(Rsi(14), source: candles);   // its own pane, 70 / 30 levels
chart.addIndicator(Macd(), source: candles);
chart.addIndicator(Vwap(), source: candles, volume: volumeSeries);
rsi.remove();
```

73 built in. Overlays go on the price pane, the rest in a pane of their
own with their usual levels:

| Group | Indicators |
|---|---|
| Moving averages | `Sma`, `Ema`, `Wma`, `Hma`, `Dema`, `Tema`, `Rma`, `Vwma`, `Alma`, `Lsma`, `Zlema`, `T3`, `McGinley`, `Kama`, `Envelope`, `Alligator` |
| Bands, clouds, stops | `Bollinger`, `Keltner`, `Donchian`, `Ichimoku` (cloud projected ahead), `Supertrend`, `ParabolicSar`, `ChandelierExit` |
| Momentum | `Rsi`, `StochRsi`, `Stochastic`, `Macd`, `Ppo`, `WilliamsR`, `Cci`, `Roc`, `Momentum`, `Cmo`, `Tsi`, `Trix`, `UltimateOscillator`, `AwesomeOscillator`, `AcceleratorOscillator`, `Dpo`, `Coppock`, `Kst`, `FisherTransform`, `ConnorsRsi`, `Rvi`, `Smi` |
| Trend | `Adx`, `Aroon`, `Vortex`, `ElderRay`, `BalanceOfPower`, `Choppiness`, `MassIndex`, `SineWave`, `EvenBetterSinewave` |
| Volume | `Vwap`, `Obv`, `Mfi`, `Cmf`, `AccumulationDistribution`, `ChaikinOscillator`, `PriceVolumeTrend`, `VolumeIndexes` (NVI / PVI), `Klinger`, `ForceIndex`, `EaseOfMovement`, `VolumeOscillator`, `VolumeSma` |
| Volatility | `Atr`, `StandardDeviation`, `HistoricalVolatility`, `BollingerPercentB`, `BollingerWidth`, `UlcerIndex` |

`Sma`, `Ema`, `Wma`, `Bollinger`, `Rsi`, `Macd`, `Stochastic`, `Atr`,
`Vwap` and `Ichimoku` only recompute the last bar on a tick. Extend
`Indicator` (`lines`, `compute(input, from, out)`) or `TaIndicator`
(`series(bars)`) for your own, or call `computeAll` to use the math
without a chart.

## Technical analysis without a chart

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/analysis.png" width="240" alt="ZigZag, an automatic Elliott count, auto trendlines, support / resistance levels and candlestick patterns">
</p>

`Ta` has the same math as plain functions over a list of bars, plus the
analysis tools — for screeners, alerts and backtests:

```dart
final bars = [for (final c in candles) TaPoint(date: c.date, open: c.o, high: c.h, low: c.l, close: c.c, volume: c.v)];
final rsi = Ta.rsi(bars);                        // List<double?>
final zigzag = Ta.zigzag(bars, deviation: 1);    // swings of 1% or more
final waves = Ta.elliottWaves(bars);             // automatic Elliott count
final lines = Ta.autoTrendlines(bars);           // support / resistance trend lines
final levels = Ta.supportResistance(bars);       // support / resistance levels
final patterns = Ta.detectPatterns(bars);        // head & shoulders, triangles, flags…
final candlesticks = Ta.candlePatterns(bars);    // engulfing, doji, hammer…
final bullish = Ta.rsiBullishDivergence(bars);   // until a close breaks the second low
final hull = Ta.hma(bars, 21);                   // any indicator, as a series
final s = Ta.stochRsi(bars);                     // several lines come as a record: s.k, s.d
final f = Ta.fractals(bars);                     // Williams fractals: f.up, f.down (bar indices)
```

For one number per symbol — a screener column, a score — there are
readings as of the last bar:

```dart
Ta.rsiLast(bars);                       // RSI(14) now
Ta.percentFromSma(bars, 50);            // % above (+) or below (−) the SMA50
Ta.crossedAbove(Ta.sma(bars, 50), Ta.sma(bars, 200)); // golden cross in the last 3 bars
Ta.returnPercent(bars, 21);             // ~1-month return on daily bars
Ta.annualizedVolatility(bars);          // %, from bar-to-bar returns (252 a year)
Ta.maxDrawdownPercent(bars);            // deepest fall from a peak, ≤ 0
Ta.percentFromHigh(bars, window: 252);  // % below the 52-week high
Ta.volumeRatio(bars);                   // last volume vs the 20 bars before
Ta.atrPercent(bars);                    // ATR(14) as a % of the price
```

Every result lines up with the bars, `null` through the warm-up. The
Analysis demo in the example app draws them on a chart: the ZigZag as a line
series, the Elliott count as a `PathDrawing`, trend lines as
`TrendLineDrawing`s, levels with `PriceLevelsPrimitive` and candlestick
patterns as markers.

Implement `TaBar` on your own bar class to pass it in directly. Import
`package:swm_chart/ta.dart` for just this part.

## Legend and tooltip

```dart
createLegend(chart, const LegendOptions(title: 'BTC/USD · 1h'));
createLegend(chart, const LegendOptions(mode: LegendMode.tooltip));
```

Rows at the top-left of each pane (OHLC and change for candles, one row per
indicator) follow the crosshair, or show the last bar when it is hidden. In
tooltip mode a box follows the crosshair instead. Prices are shown as prices
even on a percentage scale.
The [Indicators](#indicators) screenshots show both: the legend on the
left, the tooltip on the right.

## Drawing tools

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/drawing_tools.png" width="240" alt="Fibonacci retracement, Elliott wave, trend line, rectangle, horizontal line and text">
</p>

`DrawingEditor` puts a drawing layer on a pane and edits it with the pointer:

```dart
final editor = DrawingEditor(chart,
    onCreated: (d) => save(d), onChanged: (d) => save(d));

// pick a tool: taps place the anchors, or drag out a two-point tool
editor.tool = (id, anchors) => TrendLineDrawing(id: id, anchors: anchors, extendRight: true);

// without a tool: tap selects, drag moves, drag a handle reshapes
editor.deleteSelected();
```

Built in:

| Group | Drawings |
|---|---|
| Lines | `TrendLineDrawing` (also ray, extended line, arrow), `HorizontalLineDrawing` (line, ray), `VerticalLineDrawing`, `CrossLineDrawing` |
| Channels | `ParallelChannelDrawing`, `RegressionTrendDrawing`, `PitchforkDrawing` (Andrews, Schiff, modified Schiff) |
| Fibonacci, Gann | `FibRetracementDrawing`, `FibExtensionDrawing` (trend-based), `FibTimeZoneDrawing`, `GannFanDrawing` |
| Patterns | `PathDrawing` (Elliott impulse and correction, XABCD, any labels) |
| Forecasting, measuring | `PositionDrawing` (long / short: target, stop, R:R, amounts), `PriceRangeDrawing`, `DateRangeDrawing`, `MeasureDrawing`, `AnchoredVwapDrawing` (with bands) |
| Shapes, text | `RectangleDrawing`, `EllipseDrawing`, `FreehandDrawing`, `TextDrawing`, `CalloutDrawing` |

`AnchoredVwapDrawing` and `RegressionTrendDrawing` read the price series
(`source`); give the codec the same series to load them
(`DrawingCodec(source: candles, volume: volume)`).

**Undo / redo.** `editor.undo()` / `editor.redo()` step through adding,
moving, reshaping and deleting (`canUndo`, `canRedo`, `onHistoryChanged`).
`editor.update(id, (d) => ...)` changes a drawing's style, text or lock as
one undoable step; `editor.duplicate(id)` copies one.

**Save / load.** `DrawingCodec` saves drawings as JSON with the anchors
stored by time, so they stay put when older history is paged in:

```dart
final codec = DrawingCodec();
final saved = jsonEncode(codec.encodeAll(editor.drawings, chart.timeScale().logicalToTime));
// later, once the data is loaded:
editor.layer.drawings = codec.decodeAll(jsonDecode(saved), chart.timeScale().timeToLogical);
```

**Alerts on drawings.** `Drawing.pricesAt(logical)` / `editor.pricesAt(time)`
give a drawing's price(s) at a bar — e.g. to alert when the price crosses a
trend line.

Anchors are a fractional logical index and a price, so drawings can extend
past the last bar. For anything else, extend `Drawing` (`anchorCount`,
`paint`, `hitDistance`). Set `snap` for a magnet, `keepTool` to draw several
in a row, and `TrackingModeOptions(longPressCrosshair: false)` to edit with
long presses.

Lower level: `chart.subscribePointer` offers each drag (and long press) in a
pane to your handler; return `true` on `down` to take it, and the chart
won't scroll. `PaneApi.priceToCoordinate` / `coordinateToPrice` and the
`price` on click events convert between pixels and prices.

## Orders, positions and alerts

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/orders.png" width="240" alt="Position with P&L, take profit, stop loss, a buy limit order and a price alert">
</p>

```dart
final trading = TradingLines(candles,
    onDragEnd: (line) => broker.modify(line.id, line.price),
    onAlert: (alert, price) => notify('${alert.id} at $price'));
trading
  ..add(TradingLine(id: 'pos', kind: TradingLineKind.position, price: 29730, quantity: 0.5))
  ..add(TradingLine(id: 'tp', kind: TradingLineKind.takeProfit, price: 30480, quantity: 0.5))
  ..add(TradingLine(id: 'sl', kind: TradingLineKind.stopLoss, price: 29340, quantity: 0.5))
  ..add(TradingLine(id: 'a1', kind: TradingLineKind.alert, price: 30240));
```

Orders, TP / SL and alerts can be dragged (rounded to the price step);
labels show the quantity and P&L against the position or the last price.
Alerts fire when the last price crosses them (`AlertCondition`).

## Overlays

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/overlays.png" width="240" alt="Bollinger band fill, pivot levels with axis labels and a volume profile">
</p>

Primitives attached to a series with `series.attachPrimitive(...)`:

- `BandFillPrimitive`: a filled band between two lines (Bollinger, Keltner,
  an Ichimoku cloud with a second colour where the lines cross).
- `PriceLevelsPrimitive`: pivots, support / resistance, Fibonacci zones,
  with optional axis labels and hit ids.
- `VolumeProfilePrimitive` and `SessionVolumeProfilePrimitive`: see
  [Volume profile](#volume-profile).
- `FanPrimitive`: see [Forecast fan](#forecast-fan).

## Volume profile

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/session_volume_profile.png" width="240" alt="A volume profile per day with its value area and point of control">
</p>

```dart
final vp = Ta.volumeProfile(bars, buckets: 32);
print('POC ${vp.pocPrice}, value area ${vp.valueAreaLow}–${vp.valueAreaHigh}');

candles.attachPrimitive(VolumeProfilePrimitive(
  bins: [for (final b in vp.buckets)
    VolumeProfileBin(low: b.priceLow, high: b.priceHigh, volume: b.volume, upVolume: b.upVolume)],
  options: const VolumeProfileOptions(valueArea: 0.7), // VAH / VAL dashed, the rest dimmed
));

// one profile per trading day, each over its own bars (intraday data)
final sessions = Ta.sessionVolumeProfiles(bars, buckets: 24);
candles.attachPrimitive(SessionVolumeProfilePrimitive(sessions: [
  for (final s in sessions)
    SessionProfile(from: times[s.from], to: times[s.to], bins: [
      for (final b in s.profile.buckets)
        VolumeProfileBin(low: b.priceLow, high: b.priceHigh, volume: b.volume, upVolume: b.upVolume),
    ]),
]));
```

The value area is the range around the point of control holding 70% of the
volume (`Ta.valueAreaShare`), grown toward the busier side one row at a
time; `Ta.valueArea(volumes, poc)` computes it for any profile. Sessions are
calendar days by default — pass `sessionOf` for anything else. To follow the
bars on screen, refit the bins in `subscribeVisibleLogicalRangeChange`.

## Forecast fan

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/forecast_fan.png" width="240" alt="Forecast fan with 80% and 95% ranges">
</p>

```dart
final fan = FanPrimitive(
  anchorTime: last.time,
  anchorValue: last.close,
  steps: [for (final s in forecast)
    FanStep(mid: s.mid, ranges: [(s.lo80, s.hi80), (s.lo95, s.hi95)])],
);
candles.attachPrimitive(fan);
chart.timeScale().applyOptions(const TimeScaleOptions(rightOffset: 20)); // room ahead
```

Steps sit on the logical index past the last bar, so no whitespace data is
needed; the ranges take part in autoscale.

## Chart types and timeframes

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/heikin_ashi.png" width="240" alt="Heikin-Ashi candles">
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/renko.png" width="240" alt="Renko bricks">
</p>

```dart
candles.setData(heikinAshi(bars));
candles.setData(renko(bars, boxSize: 50));   // also lineBreak, rangeBars
candles.setData(pointAndFigure(bars, boxSize: autoBoxSize(bars)));   // X / O columns
line.setData(kagi(bars, reversal: 150));      // thick (yang) and thin (yin) colors
final hourly = resample(minuteBars, const Timeframe.hours(1));   // .weeks(), .months()
final live = Resampler(const Timeframe.minutes(15));
candles.update(live.add(tick));                  // streaming
```

## Compare symbols

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/compare.png" width="240" alt="BTC compared with ETH and SOL on a percentage scale">
</p>

```dart
chart.addComparison(ethBars, title: 'ETH');   // switches the scale to %
chart.addComparison(solBars, title: 'SOL');
```

Removing the last comparison (`removeComparison`) restores the scale mode.

## Several charts in step

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/crosshair_sync.png" width="240" alt="1h and 4h charts with synced crosshairs">
</p>

```dart
final sync = CrosshairSync([(hourlyChart, hourlyCandles), (fourHourChart, fourHourCandles)]);
// …
sync.dispose();
```

Pointing at a moment on one chart moves every other chart's crosshair to the
same time — across symbols, and across intervals: on a 4h chart it lands on
the bar holding that hour. `timeScale().timeToLogical` / `logicalToTime`
convert between times and fractional bar indices, between bars and past them.

## Sparklines, donuts and gauges

<p>
  <img src="https://raw.githubusercontent.com/KSD-CO/swm-chart/main/screenshots/watchlist.png" width="240" alt="Watchlist with sparklines and a portfolio donut">
</p>

For list rows and cards, `SwmSparkline` draws a small line without a chart
engine behind it — no axes, scales or gestures:

```dart
SwmSparkline(
  values: closes,          // oldest first; non-finite values are skipped
  width: 80,
  height: 32,
  baseline: previousClose, // optional dashed reference; decides green / red
  curved: true,
)
```

With `splitAtBaseline: true` the line is colored by side instead: green
where it runs above the `baseline` (the first value when there is none) and
red below, each with its fill reaching toward that level — a market's trend
since the open, say:

```dart
SwmSparkline(values: marketCaps, height: 44, splitAtBaseline: true)
```

`minValue` / `maxValue` fix the scale — to line up with axis labels drawn
beside it, or to stack several sparklines on one scale — and `gridLines`
draws evenly spaced lines across, top to bottom:

```dart
SwmSparkline(values: equity, height: 200, minValue: 9000, maxValue: 14000, gridLines: 6)
```

`SwmSparklinePainter` paints the same line onto any `Canvas`, e.g. into an
image with a `PictureRecorder`.

`SwmDonut` shows shares of a whole, e.g. a portfolio's allocation:

```dart
SwmDonut(
  slices: [
    for (final h in holdings) SwmDonutSlice(value: h.value, color: h.color),
  ],
  size: 130,
  innerRadius: 38,
  thickness: 30,
  selected: touched,                       // drawn thicker
  onSelect: (i) => setState(() => touched = i), // null on release
  center: Text(touched == null ? 'Total' : holdings[touched!].symbol),
)
```

`SwmGauge` reads one value between two ends — a sentiment score, a risk
level, a progress ring. Each layer is optional: a track, colored zones (or
a gradient), a fill up to the value, labels, a needle and a knob. The arc
sizes itself to its box, with room for the labels and the knob:

```dart
SwmGauge(                               // a Fear & Greed dial
  value: score / 100,                   // 0–1
  zones: const [
    SwmGaugeZone(share: 0.25, color: Colors.red),
    SwmGaugeZone(share: 0.5, color: Colors.amber),
    SwmGaugeZone(share: 0.25, color: Colors.green),
  ],
  zoneGap: 0.02,
  needleColor: Colors.white,
  labels: const ['0', '50', '100'],
)

SwmGauge(                               // a progress ring with the figure inside
  value: 0.74,
  startAngle: -pi / 2,
  sweepAngle: 2 * pi,
  thickness: 11,
  trackColor: Colors.white10,
  fillColor: Colors.teal,
  child: const Center(child: Text('74%')),
)
```

`otherZonesOpacity` mutes every zone but the value's own, and a
`SwmGaugeKnob` (with an optional ring) marks the value on the arc.
`SwmGaugePainter` paints it onto any `Canvas`.

`SwmScaleBar` is its straight cousin — a sentiment strip, a buy / sell
meter, a progress bar — with the same optional layers plus ticks across it
and labels underneath. It takes the width it's given and the height it
needs:

```dart
SwmScaleBar(
  value: score / 100,
  thickness: 4,
  trackColor: Colors.white10,
  colors: const [Colors.red, Colors.amber, Colors.green],
  fillToValue: true,                    // the gradient up to the value only
  knob: const SwmGaugeKnob(radius: 5, color: Colors.white),
  ticks: const [0.5],                   // the neutral middle
  labels: const ['0', '50', '100'],
)
```

`clipToBar` keeps a knob taller than the bar inside it, as a bright patch.

## Order book depth

`SwmDepthChart` piles up an order book: bids to the left of the mid price,
asks to the right, each level adding to the total from the best price
out. The mid price and spread sit on top; hover or drag for the total at a
price.

```dart
SwmDepthChart(
  bids: [for (final b in book.bids) DepthLevel(b.price, b.size)],
  asks: [for (final a in book.asks) DepthLevel(a.price, a.size)],
  range: 0.02,   // ±2% around the mid; null shows every level
  height: 220,
)
```

`DepthBook` gives the running totals, mid and spread on their own, and
`DepthChartPainter` paints onto any `Canvas`.

## Custom series and primitives

Custom series: implement `CustomSeriesView<T>` (`priceValues`, `draw`) and
add it with `chart.addCustomSeries(view)`.

Custom drawings: extend `ChartPrimitive` (override `paint`, `priceAxisLabels`,
`timeAxisLabels`, `autoscaleInfo`, `hitTest`) and attach it with
`series.attachPrimitive(...)` or `pane.attachPrimitive(...)`. The paint
context gives the crosshair's bar (`crosshairIndex`) and position.

## Interaction

| | Touch | Mouse |
|---|---|---|
| Crosshair | tap to show / hide, then drag to move it; or long-press and move | follows the pointer |
| Scroll / zoom | drag (locked to its main direction), pinch | drag, wheel |
| Scale an axis | drag it; double-tap resets | drag it; double-click resets |
| Resize panes | drag the separator | drag the separator (`resizeRow` cursor) |

## Performance

Frame times in profile mode with 100k candles plus 100k volume columns
(`example/integration_test/perf_test.dart`):

| Scenario | iPhone build / raster (avg, ms) | macOS build / raster (avg, ms) |
|---|---|---|
| Scroll at normal zoom | 1.9 / 1.4 | 1.0 / 1.2 |
| Realtime update every frame | 2.1 / 1.9 | 1.3 / 1.7 |
| Crosshair moving | 1.9 / 2.3 | 0.6 / 0.9 |
| All 100k visible, conflation on | 2.4 / 2.1 | 1.1 / 1.2 |
| All 100k visible, conflation off | 28.7 / 16.9 | 16 / 8 |

The chart paints in two layers: a crosshair move or the last price pulse
repaints only the overlay (crosshair, legend, trading lines, drawings), not
the series.

When users can zoom out over tens of thousands of bars, turn on
`TimeScaleOptions(enableConflation: true)` (optionally with
`precomputeConflationOnInit`), as upstream recommends.

Marker texts, drawing labels and legend lines are laid out once and
reused across frames, so a busy chart (10 000 bars, 300 text markers, 30
labelled drawings) pans in about 2 ms a frame in a widget test
(`flutter test benchmark/chart_benchmark.dart`).

Run the device benchmark yourself:

```sh
cd example
flutter drive --profile -d <device> \
  --driver=test_driver/perf_driver.dart --target=integration_test/perf_test.dart
```

## Example app

`example/` has six tabs:

- **Trading**: switchable series types, volume, SMA, an RSI pane with
  buy/sell markers, a watermark, live updates, an OHLC legend, history
  lazy-loading, log/percentage scales, dark mode.
- **Pro**: `SwmProChart` with live ticks, four intervals, and buttons that
  save the whole chart to JSON and restore it.
- **Yields** and **Options**: the two non-time chart types.
- **Pro tools**: drawings, overlays, indicators, orders, trend indicators
  with a tooltip, technical analysis, session volume profiles, a forecast
  fan, Heikin-Ashi, Renko, compare and synced 1h / 4h charts.
- **Watchlist**: sparklines and a donut.

```sh
cd example && flutter run
```

Every screenshot in this README comes from it: `tool/screenshots.sh <simulator-udid>`.

## Notes

- `time` is a `num`: UTC seconds on time charts, months on yield curves,
  prices on options charts. `series.data()` returns values and whitespace.
- Labels use the UTC components of `time`. To show exchange-local time, shift
  the timestamps or pass `LocalizationOptions.timeFormatter` /
  `TimeScaleOptions.tickMarkFormatter`.
- Inside a vertical `ListView`, vertical drags go to the list; set
  `handleScroll: HandleScrollOptions(vertTouchDrag: false)` so the chart never
  claims them.
- `SwmChart(semanticsLabel: ...)` names the chart for screen readers; its
  value lists each series' last value.
- `SeriesOptions` are generated by `tool/gen_series_options.py`; edit the
  script, not `lib/src/series_options.dart`.

## License & attribution

Apache License 2.0 (see `LICENSE` and `NOTICE`). The code is derived from
TradingView Lightweight Charts™. Upstream's NOTICE requires apps that use it
to show attribution to TradingView with a link to
https://www.tradingview.com/, e.g. on an About screen. The chart can show
the TradingView logo for you (`layout.attributionLogo: true`, off by default;
pass `SwmChart(onAttributionLogoTap: ...)` to open the link).
