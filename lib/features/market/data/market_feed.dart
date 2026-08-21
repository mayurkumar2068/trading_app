import 'dart:async';
import 'dart:math';

import 'package:trading_app/core/constants.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/domain/quote.dart';

/// The tick engine. A plain Dart object, independent of the widget tree —
/// it is exposed via a Riverpod provider but does not depend on one, so
/// in-app navigation needs nothing special to keep it alive.
///
/// [latest] is the authoritative price map, mutated on *every* tick and
/// never throttled — order execution reads from here. Rendering instead
/// reads a throttled per-frame snapshot built by [TickCoalescer] from the
/// [onTicks] callback this class fires.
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
  }

  final Random _random;
  double _ticksPerSecondPerStock;
  late final Map<String, Quote> _latest;
  Timer? _timer;

  /// Fractional symbol-ticks carried over between scheduler fires so the
  /// configured rate is honoured on average even though each fire must
  /// emit a whole number of ticks.
  double _carry = 0;

  /// Fired once per scheduler tick with the set of symbols that moved.
  /// [TickCoalescer] listens to this to mark rows dirty; it never fires
  /// per-symbol, which is what keeps this a fixed-cost single timer
  /// regardless of the configured rate.
  void Function(Set<String> dirtySymbols)? onTicks;

  Map<String, Quote> get latest => _latest;

  double get ticksPerSecondPerStock => _ticksPerSecondPerStock;
  set ticksPerSecondPerStock(double value) => _ticksPerSecondPerStock = value;

  bool get isRunning => _timer != null;

  /// Starts the single scheduler timer. Idempotent.
  void start() {
    _timer ??= Timer.periodic(kSchedulerTick, (_) => _fire(kSchedulerTick));
  }

  /// Stops the scheduler timer without losing state — call on
  /// `AppLifecycleState.paused`.
  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  /// Advances prices by [elapsed] wall-clock time in a single catch-up
  /// step, then resumes normal ticking. Called on `resume` so prices are
  /// current on return rather than frozen at the moment of backgrounding.
  void catchUp(Duration elapsed) {
    if (elapsed > Duration.zero) {
      _fire(elapsed);
    }
    start();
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

    // Cap a single fire's work so a long background catch-up can't emit
    // an unbounded number of ticks synchronously on resume.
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

    // Guard: clamp to +-20% band around the day's open, hard floor at ₹1.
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
  }

  double? _spareGaussian;

  /// Box-Muller transform, cached one-per-pair — `dart:math`'s `Random`
  /// has no built-in gaussian sampler.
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
