import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/market/data/tick_coalescer.dart';
import 'package:trading_app/features/market/domain/candle.dart';
import 'package:trading_app/features/market/domain/market_snapshot.dart';
import 'package:trading_app/features/market/domain/quote.dart';

/// Simulated tick rate, ticks/sec/stock. Driven by the debug settings
/// slider; presets 1x/5x/10x, where 10x = 100 ticks/sec overall.
final tickRateProvider = StateProvider<double>(
  (ref) => kDefaultTicksPerSecondPerStock,
);

/// The tick engine. A plain object kept alive for the app's lifetime by
/// this provider — never rebuilt on navigation, so prices keep moving in
/// the background exactly as they would on a real trading terminal.
final marketFeedProvider = Provider<MarketFeed>((ref) {
  final feed = MarketFeed(ticksPerSecondPerStock: ref.read(tickRateProvider));
  ref.listen<double>(
    tickRateProvider,
    (_, next) => feed.ticksPerSecondPerStock = next,
  );
  ref.onDispose(feed.dispose);
  return feed;
});

/// The immutable per-frame snapshot every screen reads from. Rows and
/// aggregate summaries alike watch this (via `.select`), which is what
/// guarantees they agree at any moment.
final marketSnapshotProvider =
    NotifierProvider<MarketSnapshotNotifier, MarketSnapshot>(
      MarketSnapshotNotifier.new,
    );

class MarketSnapshotNotifier extends Notifier<MarketSnapshot> {
  late final TickCoalescer _coalescer;

  @override
  MarketSnapshot build() {
    final feed = ref.watch(marketFeedProvider);
    _coalescer = TickCoalescer(
      feed: feed,
      onFlush: (snapshot) => state = snapshot,
    );
    _coalescer.attach();
    feed.start();

    ref.onDispose(() {
      _coalescer.detach();
      feed.pause();
    });

    return MarketSnapshot(quotes: Map.unmodifiable(feed.latest), frameId: 0);
  }

  /// Pauses the feed (app backgrounded).
  void pauseFeed() => ref.read(marketFeedProvider).pause();

  /// Resumes the feed, catching prices up to the current instant, then
  /// republishes an immediate snapshot so the UI doesn't wait for the
  /// next natural tick to reflect it.
  void resumeFeed(Duration elapsed) {
    ref.read(marketFeedProvider).catchUp(elapsed);
    _coalescer.flushNow();
  }
}

/// A single row's only price-relevant input: its own quote, resolved by
/// symbol out of the shared snapshot. This — not a price passed down by
/// list index — is the whole mechanism behind "no stale ticks on the
/// wrong row after reorder" and "same stock in two watchlists shows the
/// same price": every subscriber reads the same map entry.
final quoteProvider = Provider.family<Quote?, String>((ref, symbol) {
  return ref.watch(marketSnapshotProvider.select((s) => s.quotes[symbol]));
});

/// Rolling OHLC series for [symbol]. Re-reads the feed whenever the
/// coalesced frame advances so the chart animates with the tape.
final candlesProvider = Provider.family<List<CandleBar>, String>((ref, symbol) {
  ref.watch(marketSnapshotProvider.select((s) => s.frameId));
  return ref.watch(marketFeedProvider).candlesFor(symbol);
});

/// Top movers by absolute day change % — for the Groww-style dashboard.
final topMoversProvider = Provider<List<Quote>>((ref) {
  final quotes = ref.watch(marketSnapshotProvider.select((s) => s.quotes));
  final list = quotes.values.toList()
    ..sort((a, b) => b.changePct.abs().compareTo(a.changePct.abs()));
  return list.take(5).toList(growable: false);
});
