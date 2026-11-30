import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/data/market_feed.dart';

void main() {
  group('MarketFeed', () {
    test('a fixed seed produces a deterministic price path', () {
      final feedA = MarketFeed(seed: 7);
      final feedB = MarketFeed(seed: 7);

      feedA.catchUp(const Duration(seconds: 1));
      feedA.pause();
      feedB.catchUp(const Duration(seconds: 1));
      feedB.pause();

      for (final symbol in kSymbols) {
        expect(
          feedA.latest[symbol]!.ltp,
          feedB.latest[symbol]!.ltp,
          reason: symbol,
        );
        expect(
          feedA.latest[symbol]!.tickId,
          feedB.latest[symbol]!.tickId,
          reason: symbol,
        );
      }
    });

    test('stress mode emits the configured aggregate tick volume', () {
      final feed = MarketFeed(seed: 42, ticksPerSecondPerStock: 5);
      Set<String>? dirtySymbols;
      var callbacks = 0;
      feed.onTicks = (dirty) {
        callbacks++;
        dirtySymbols = dirty;
      };

      feed.catchUp(const Duration(seconds: 2));
      feed.pause();

      final totalTicks = feed.latest.values.fold<int>(
        0,
        (sum, quote) => sum + quote.tickId,
      );
      expect(totalTicks, 100, reason: '5 ticks × 10 stocks × 2 seconds');
      expect(callbacks, 1);
      expect(dirtySymbols, isNotEmpty);
    });

    test('tick rate can be changed without replacing the feed', () {
      final feed = MarketFeed(seed: 17, ticksPerSecondPerStock: 1);
      feed.ticksPerSecondPerStock = 10;

      feed.catchUp(const Duration(seconds: 1));
      feed.pause();

      final totalTicks = feed.latest.values.fold<int>(
        0,
        (sum, quote) => sum + quote.tickId,
      );
      expect(totalTicks, 100);
    });

    test('different seeds diverge', () {
      final feedA = MarketFeed(seed: 1);
      final feedB = MarketFeed(seed: 2);

      feedA.catchUp(const Duration(seconds: 1));
      feedA.pause();
      feedB.catchUp(const Duration(seconds: 1));
      feedB.pause();

      final anyDifferent = kSymbols.any(
        (s) => feedA.latest[s]!.ltp != feedB.latest[s]!.ltp,
      );
      expect(anyDifferent, isTrue);
    });

    test(
      'price never drops below the hard floor or outside the open-price band',
      () {
        final feed = MarketFeed(seed: 99, ticksPerSecondPerStock: 50);

        feed.catchUp(const Duration(seconds: 30));
        feed.pause();

        for (final stock in kSeedStocks) {
          final q = feed.latest[stock.symbol]!;
          final band = (stock.openPaise * kPriceBandFraction).round();
          expect(q.ltp.paise, greaterThanOrEqualTo(kPriceFloorPaise));
          expect(q.ltp.paise, greaterThanOrEqualTo(stock.openPaise - band));
          expect(q.ltp.paise, lessThanOrEqualTo(stock.openPaise + band));
        }
      },
    );
  });
}
