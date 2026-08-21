import 'package:trading_app/features/market/domain/quote.dart';

/// An immutable per-frame snapshot of every symbol's quote.
///
/// Rows and the aggregate summary both read the *same* snapshot, so the
/// summary provably equals the sum of visible rows every frame — reading
/// [quotes] directly from the feed's authoritative map instead would
/// occasionally disagree with individual rows by one tick.
class MarketSnapshot {
  const MarketSnapshot({required this.quotes, required this.frameId});

  final Map<String, Quote> quotes;

  /// Increments once per flush. Useful for tests/debug overlays; not
  /// itself part of row equality (rows key off their own [Quote]).
  final int frameId;

  static const empty = MarketSnapshot(quotes: {}, frameId: 0);
}
