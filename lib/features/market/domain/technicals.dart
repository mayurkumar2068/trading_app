import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/domain/candle.dart';

/// Classic pivot levels + a lightweight RSI from candle closes — enough
/// to mirror Groww's "Technical Overview" without a charting SDK.
class TechnicalLevels {
  const TechnicalLevels({
    required this.pivot,
    required this.r1,
    required this.r2,
    required this.s1,
    required this.s2,
    required this.rsi,
    required this.sessionHigh,
    required this.sessionLow,
  });

  final Money pivot;
  final Money r1;
  final Money r2;
  final Money s1;
  final Money s2;
  final double rsi;
  final Money sessionHigh;
  final Money sessionLow;

  String get rsiBias {
    if (rsi >= 70) return 'Overbought';
    if (rsi <= 30) return 'Oversold';
    return 'Neutral';
  }

  static TechnicalLevels fromCandles(List<CandleBar> candles, Money ltp) {
    if (candles.isEmpty) {
      return TechnicalLevels(
        pivot: ltp,
        r1: ltp,
        r2: ltp,
        s1: ltp,
        s2: ltp,
        rsi: 50,
        sessionHigh: ltp,
        sessionLow: ltp,
      );
    }

    var high = candles.first.highPaise;
    var low = candles.first.lowPaise;
    for (final c in candles) {
      if (c.highPaise > high) high = c.highPaise;
      if (c.lowPaise < low) low = c.lowPaise;
    }
    final close = candles.last.closePaise;
    final p = ((high + low + close) / 3).round();
    final r1 = 2 * p - low;
    final s1 = 2 * p - high;
    final r2 = p + (high - low);
    final s2 = p - (high - low);

    return TechnicalLevels(
      pivot: Money(p),
      r1: Money(r1),
      r2: Money(r2),
      s1: Money(s1),
      s2: Money(s2),
      rsi: _rsi(candles),
      sessionHigh: Money(high),
      sessionLow: Money(low),
    );
  }

  /// Wilder-style RSI on closes, period 14 (or shorter if fewer bars).
  static double _rsi(List<CandleBar> candles) {
    if (candles.length < 3) return 50;
    final period = candles.length > 14 ? 14 : candles.length - 1;
    var gains = 0.0;
    var losses = 0.0;
    final start = candles.length - period - 1;
    for (var i = start + 1; i < candles.length; i++) {
      final delta = candles[i].closePaise - candles[i - 1].closePaise;
      if (delta >= 0) {
        gains += delta;
      } else {
        losses -= delta;
      }
    }
    if (losses == 0) return 100;
    final rs = (gains / period) / (losses / period);
    return 100 - (100 / (1 + rs));
  }
}
