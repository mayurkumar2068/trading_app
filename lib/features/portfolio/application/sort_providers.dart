import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/domain/quote.dart';
import 'package:trading_app/features/portfolio/application/holdings_controller.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';

enum HoldingSortKey { pnl, symbol, currentValue }

final holdingSortKeyProvider = StateProvider<HoldingSortKey>(
  (ref) => HoldingSortKey.pnl,
);

/// A holding combined with its live quote — the view model a holdings
/// row renders from.
class HoldingView {
  const HoldingView({required this.holding, required this.quote});

  final Holding holding;
  final Quote? quote;

  Money get currentValue =>
      quote == null ? holding.totalCost : quote!.ltp * holding.qty;
  Money get pnl => currentValue - holding.totalCost;
  double get pnlPct =>
      holding.totalCost.isZero ? 0 : pnl.paise / holding.totalCost.paise * 100;
}

/// A single row's P&L, resolved by symbol — updates every frame via
/// `.select`, independent of list order or the rest of the list.
final holdingViewProvider = Provider.family<HoldingView?, String>((
  ref,
  symbol,
) {
  final holding = ref.watch(
    holdingsControllerProvider.select((holdings) {
      for (final h in holdings) {
        if (h.symbol == symbol) return h;
      }
      return null;
    }),
  );
  if (holding == null) return null;
  final quote = ref.watch(quoteProvider(symbol));
  return HoldingView(holding: holding, quote: quote);
});

/// Total invested / current value, derived from the same snapshot the
/// rows render — summary equals sum of rows by construction, every
/// frame. This is a single small widget, not the list, so re-rendering
/// it on every tick is cheap and intentional.
final portfolioTotalsProvider = Provider<(Money invested, Money current)>((
  ref,
) {
  final holdings = ref.watch(holdingsControllerProvider);
  final snapshot = ref.watch(marketSnapshotProvider);
  var invested = Money.zero;
  var current = Money.zero;
  for (final h in holdings) {
    invested += h.totalCost;
    final ltp = snapshot.quotes[h.symbol]?.ltp ?? h.avgCost;
    current += ltp * h.qty;
  }
  return (invested, current);
});

/// Symbol order for the holdings list.
///
/// The tension: re-sorting on every frame while prices tick would rebuild
/// the whole list, contradicting "P&L updates without re-rendering the
/// entire list". Resolution — decouple ordering cadence from value
/// cadence: membership (a buy/sell adding or removing a row) is reflected
/// immediately; the *order* among existing rows is recomputed on a 500ms
/// timer, so a row crossing loss->gain reorders within half a second
/// rather than the list re-sorting up to 60 times a second.
final sortedHoldingSymbolsProvider =
    NotifierProvider<SortedHoldingSymbolsNotifier, List<String>>(
      SortedHoldingSymbolsNotifier.new,
    );

class SortedHoldingSymbolsNotifier extends Notifier<List<String>> {
  Timer? _timer;
  List<String> _members = const [];

  @override
  List<String> build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _resort(),
    );

    // Watched: membership changes (buy/sell) and sort-key changes both
    // reorder immediately. Prices are deliberately *read*, not watched,
    // in _computeOrder below — that's what keeps this provider off the
    // per-frame rebuild path.
    final symbols = ref.watch(
      holdingsControllerProvider.select(
        (holdings) => holdings.map((h) => h.symbol).toSet(),
      ),
    );
    ref.watch(holdingSortKeyProvider);

    _members = symbols.toList();
    return _computeOrder(_members);
  }

  void _resort() {
    if (_members.isEmpty) return;
    final next = _computeOrder(_members);
    if (!_sameOrder(state, next)) state = next;
  }

  List<String> _computeOrder(List<String> members) {
    final snapshot = ref.read(marketSnapshotProvider);
    final holdings = ref.read(holdingsControllerProvider);
    final sortKey = ref.read(holdingSortKeyProvider);
    final bySymbol = {for (final h in holdings) h.symbol: h};

    final views = [
      for (final symbol in members)
        if (bySymbol[symbol] != null)
          HoldingView(
            holding: bySymbol[symbol]!,
            quote: snapshot.quotes[symbol],
          ),
    ];

    switch (sortKey) {
      case HoldingSortKey.pnl:
        views.sort((a, b) => b.pnl.compareTo(a.pnl));
      case HoldingSortKey.symbol:
        views.sort((a, b) => a.holding.symbol.compareTo(b.holding.symbol));
      case HoldingSortKey.currentValue:
        views.sort((a, b) => b.currentValue.compareTo(a.currentValue));
    }
    return [for (final v in views) v.holding.symbol];
  }

  bool _sameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
