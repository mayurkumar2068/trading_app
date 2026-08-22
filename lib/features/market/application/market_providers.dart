import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/data/market_feed.dart';
import 'package:trading_app/features/market/data/tick_coalescer.dart';
import 'package:trading_app/features/market/domain/candle.dart';
import 'package:trading_app/features/market/domain/market_snapshot.dart';
import 'package:trading_app/features/market/domain/quote.dart';

final tickRateProvider = StateProvider<double>(
  (ref) => kDefaultTicksPerSecondPerStock,
);

final marketFeedProvider = Provider<MarketFeed>((ref) {
  final feed = MarketFeed(ticksPerSecondPerStock: ref.read(tickRateProvider));
  ref.listen<double>(
    tickRateProvider,
    (_, next) => feed.ticksPerSecondPerStock = next,
  );
  ref.onDispose(feed.dispose);
  return feed;
});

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

  void pauseFeed() => ref.read(marketFeedProvider).pause();

  void resumeFeed(Duration elapsed) {
    ref.read(marketFeedProvider).catchUp(elapsed);
    _coalescer.flushNow();
  }
}

final quoteProvider = Provider.family<Quote?, String>((ref, symbol) {
  return ref.watch(marketSnapshotProvider.select((s) => s.quotes[symbol]));
});

final candlesProvider = Provider.family<List<CandleBar>, String>((ref, symbol) {
  ref.watch(marketSnapshotProvider.select((s) => s.frameId));
  return ref.watch(marketFeedProvider).candlesFor(symbol);
});

final topMoversProvider = Provider<List<Quote>>((ref) {
  final quotes = ref.watch(marketSnapshotProvider.select((s) => s.quotes));
  final list = quotes.values.toList()
    ..sort((a, b) => b.changePct.abs().compareTo(a.changePct.abs()));
  return list.take(5).toList(growable: false);
});
