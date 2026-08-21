import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/data/market_feed.dart';

void main() {
  group('MarketFeed', () {
    test('a fixed seed produces a deterministic price path', () {
      final feedA = MarketFeed(seed: 7);
      final feedB = MarketFeed(seed: 7);

      // Drive both feeds through the same number of scheduler fires
      // without a running Timer (call the private tick path indirectly
      // via catchUp, which runs one synchronous fire).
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
        // A long catch-up forces many ticks per symbol synchronously.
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
