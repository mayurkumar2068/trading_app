import 'dart:async';
import 'dart:math';

import 'package:trading_app/core/constants.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/domain/candle.dart';
import 'package:trading_app/features/market/domain/quote.dart';

/// Candle bucket width for the realtime chart. Short enough to feel live
/// in a demo; long enough that 40 bars fit a phone width.
const int kCandleBucketMs = 2000;
const int kMaxCandlesPerSymbol = 48;

/// The tick engine. A plain Dart object, independent of the widget tree —
/// it is exposed via a Riverpod provider but does not depend on one, so
/// in-app navigation needs nothing special to keep it alive.
///
/// [latest] is the authoritative price map, mutated on *every* tick and
/// never throttled — order execution reads from here. Rendering instead
/// reads a throttled per-frame snapshot built by [TickCoalescer] from the
/// [onTicks] callback this class fires.
///
/// Also maintains a rolling OHLC candle series per symbol so the stock
/// detail screen can paint a Groww-style realtime chart without a
/// separate network feed.
class MarketFeed {
  MarketFeed({
    List<SeedStock> stocks = kSeedStocks,
    int? seed,
    double ticksPerSecondPerStock = kDefaultTicksPerSecondPerStock,
  }) : _random = Random(seed),
       _ticksPerSecondPerStock = ticksPerSecondPerStock {
    _latest = {
      for (final s in stocks)
        s.symbol: Quote(
          symbol: s.symbol,
          name: s.name,
          ltp: s.open,
          open: s.open,
          change: Money.zero,
          changePct: 0,
          direction: Direction.flat,
          tickId: 0,
        ),
    };
    _candles = {for (final s in stocks) s.symbol: <CandleBar>[]};
    _seedHistory(stocks);
  }

  final Random _random;
  double _ticksPerSecondPerStock;
  late final Map<String, Quote> _latest;
  late final Map<String, List<CandleBar>> _candles;
  Timer? _timer;

  double _carry = 0;

  void Function(Set<String> dirtySymbols)? onTicks;

  Map<String, Quote> get latest => _latest;

  /// Immutable snapshot of candle history for [symbol] (newest last).
  List<CandleBar> candlesFor(String symbol) =>
      List.unmodifiable(_candles[symbol] ?? const []);

  double get ticksPerSecondPerStock => _ticksPerSecondPerStock;
  set ticksPerSecondPerStock(double value) => _ticksPerSecondPerStock = value;

  bool get isRunning => _timer != null;

  void start() {
    _timer ??= Timer.periodic(kSchedulerTick, (_) => _fire(kSchedulerTick));
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  void catchUp(Duration elapsed) {
    if (elapsed > Duration.zero) {
      _fire(elapsed);
    }
    start();
  }

  /// Pre-fill ~40 synthetic bars so the chart isn't empty on cold start.
  void _seedHistory(List<SeedStock> stocks) {
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final s in stocks) {
      var price = s.openPaise.toDouble();
      final list = _candles[s.symbol]!;
      for (var i = kMaxCandlesPerSymbol; i >= 1; i--) {
        final open = price.round();
        final drift = 1 + (_random.nextDouble() - 0.48) * 0.004;
        price = (price * drift).clamp(
          open * (1 - kPriceBandFraction),
          open * (1 + kPriceBandFraction),
        );
        final close = price.round().clamp(kPriceFloorPaise, 1 << 30);
        final high = max(open, close) + _random.nextInt(40);
        final low = min(open, close) - _random.nextInt(40);
        list.add(
          CandleBar(
            openPaise: open,
            highPaise: high,
            lowPaise: max(kPriceFloorPaise, low),
            closePaise: close,
            bucketStartMs: now - i * kCandleBucketMs,
          ),
        );
        price = close.toDouble();
      }
      // Align LTP to last seeded close so chart and quote agree at t0.
      final last = list.last.closePaise;
      final change = Money(last) - s.open;
      _latest[s.symbol] = _latest[s.symbol]!.copyWith(
        ltp: Money(last),
        change: change,
        changePct: s.openPaise == 0 ? 0.0 : change.paise / s.openPaise * 100,
      );
    }
  }

  void _fire(Duration period) {
    final symbols = _latest.keys.toList(growable: false);
    final n = symbols.length;
    if (n == 0) return;

    final expected =
        _ticksPerSecondPerStock * n * period.inMilliseconds / 1000.0 + _carry;
    var count = expected.floor();
    _carry = expected - count;
    if (count <= 0) return;

    count = min(count, n * 200);

    final dirty = <String>{};
    for (var i = 0; i < count; i++) {
      final symbol = symbols[_random.nextInt(n)];
      _applyTick(symbol);
      dirty.add(symbol);
    }
    if (dirty.isNotEmpty) {
      onTicks?.call(dirty);
    }
  }

  void _applyTick(String symbol) {
    final q = _latest[symbol]!;
    final gauss = _nextGaussian();
    final factor = 1 + kTickDriftMu + kTickVolatilitySigma * gauss;
    var newLtpPaise = (q.ltp.paise * factor).round();

    final openPaise = q.open.paise;
    final band = (openPaise * kPriceBandFraction).round();
    final minPaise = max(kPriceFloorPaise, openPaise - band);
    final maxPaise = openPaise + band;
    newLtpPaise = newLtpPaise.clamp(minPaise, maxPaise);

    final newLtp = Money(newLtpPaise);
    final change = newLtp - q.open;
    final changePct = openPaise == 0 ? 0.0 : change.paise / openPaise * 100;
    final direction = newLtpPaise == q.ltp.paise
        ? Direction.flat
        : (newLtpPaise > q.ltp.paise ? Direction.up : Direction.down);

    _latest[symbol] = q.copyWith(
      ltp: newLtp,
      change: change,
      changePct: changePct,
      direction: direction,
      tickId: q.tickId + 1,
    );
    _updateCandle(symbol, newLtpPaise);
  }

  void _updateCandle(String symbol, int paise) {
    final list = _candles[symbol]!;
    final now = DateTime.now().millisecondsSinceEpoch;
    final bucket = now - (now % kCandleBucketMs);
    if (list.isEmpty || list.last.bucketStartMs != bucket) {
      list.add(
        CandleBar(
          openPaise: paise,
          highPaise: paise,
          lowPaise: paise,
          closePaise: paise,
          bucketStartMs: bucket,
        ),
      );
      while (list.length > kMaxCandlesPerSymbol) {
        list.removeAt(0);
      }
    } else {
      list[list.length - 1] = list.last.copyWithClose(paise);
    }
  }

  double? _spareGaussian;

  double _nextGaussian() {
    final spare = _spareGaussian;
    if (spare != null) {
      _spareGaussian = null;
      return spare;
    }
    double u, v, s;
    do {
      u = _random.nextDouble() * 2 - 1;
      v = _random.nextDouble() * 2 - 1;
      s = u * u + v * v;
    } while (s >= 1 || s == 0);
    final mul = sqrt(-2 * log(s) / s);
    _spareGaussian = v * mul;
    return u * mul;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
