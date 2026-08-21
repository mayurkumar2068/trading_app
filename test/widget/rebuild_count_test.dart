import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/domain/market_snapshot.dart';
import 'package:trading_app/features/market/domain/quote.dart';

Quote _quote(String symbol, int paise, int tickId) => Quote(
  symbol: symbol,
  name: symbol,
  ltp: Money(paise),
  open: const Money(10000),
  change: Money(paise - 10000),
  changePct: 0,
  direction: Direction.flat,
  tickId: tickId,
);

/// A test double for [MarketSnapshotNotifier] that lets the test push
/// snapshots directly, bypassing the real random-walk feed so the
/// scenario ("only symbol A ticked") is exact rather than probabilistic.
class _TestSnapshotNotifier extends MarketSnapshotNotifier {
  @override
  MarketSnapshot build() {
    return MarketSnapshot(
      quotes: {'A': _quote('A', 10000, 0), 'B': _quote('B', 20000, 0)},
      frameId: 0,
    );
  }

  void push(MarketSnapshot next) => state = next;
}

class _BuildCounter {
  int count = 0;
}

class _CountingCell extends ConsumerWidget {
  const _CountingCell({required this.symbol, required this.counter});

  final String symbol;
  final _BuildCounter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    counter.count++;
    final quote = ref.watch(quoteProvider(symbol));
    return Text('$symbol:${quote?.ltp.paise}');
  }
}

void main() {
  testWidgets(
    'a tick for symbol A does not rebuild the cell subscribed to symbol B',
    (tester) async {
      final countA = _BuildCounter();
      final countB = _BuildCounter();

      final container = ProviderContainer(
        overrides: [
          marketSnapshotProvider.overrideWith(_TestSnapshotNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Column(
              children: [
                _CountingCell(symbol: 'A', counter: countA),
                _CountingCell(symbol: 'B', counter: countB),
              ],
            ),
          ),
        ),
      );

      expect(countA.count, 1);
      expect(countB.count, 1);

      // Push a snapshot where only A's quote changed (new tickId/price);
      // B's Quote is value-equal to the previous one.
      final notifier =
          container.read(marketSnapshotProvider.notifier)
              as _TestSnapshotNotifier;
      notifier.push(
        MarketSnapshot(
          quotes: {
            'A': _quote('A', 10100, 1),
            'B': _quote('B', 20000, 0), // unchanged
          },
          frameId: 1,
        ),
      );
      await tester.pump();

      expect(countA.count, 2, reason: 'A ticked, its cell must rebuild');
      expect(
        countB.count,
        1,
        reason: 'B did not tick, its cell must NOT rebuild',
      );
    },
  );
}
