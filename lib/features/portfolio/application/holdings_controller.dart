import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';

final holdingsControllerProvider =
    NotifierProvider<HoldingsController, List<Holding>>(HoldingsController.new);

class HoldingsController extends Notifier<List<Holding>> {
  @override
  List<Holding> build() =>
      ref.watch(appBootstrapProvider).requireValue.holdings;

  Holding? holdingFor(String symbol) {
    for (final h in state) {
      if (h.symbol == symbol) return h;
    }
    return null;
  }

  void _commit(List<Holding> next) {
    state = next;
    ref.read(holdingsRepositoryProvider).save(next);
  }

  /// `qty += q; totalCost += q * fillPrice` — exact.
  void applyBuy(String symbol, int qty, Money fillPrice) {
    final existing = holdingFor(symbol);
    final addedCost = fillPrice * qty;
    if (existing == null) {
      _commit([
        ...state,
        Holding(symbol: symbol, qty: qty, totalCost: addedCost),
      ]);
      return;
    }
    _commit([
      for (final h in state)
        if (h.symbol == symbol)
          h.copyWith(qty: h.qty + qty, totalCost: h.totalCost + addedCost)
        else
          h,
    ]);
  }

  /// Proportional average-cost sell. Returns realised P&L for this leg.
  /// Assumes the caller already validated `qty <= existing.qty`.
  Money applySell(String symbol, int qty, Money fillPrice) {
    final existing = holdingFor(symbol);
    if (existing == null) return Money.zero;

    final costRemoved = Money((existing.totalCost.paise * qty) ~/ existing.qty);
    final remainingQty = existing.qty - qty;
    final realisedPnl = (fillPrice * qty) - costRemoved;

    if (remainingQty == 0) {
      // Remove the holding entirely rather than leaving qty: 0 with a
      // 1-paise cost residue from integer division — that ghost row is
      // the classic bug this sidesteps.
      _commit(state.where((h) => h.symbol != symbol).toList());
    } else {
      _commit([
        for (final h in state)
          if (h.symbol == symbol)
            h.copyWith(
              qty: remainingQty,
              totalCost: existing.totalCost - costRemoved,
            )
          else
            h,
      ]);
    }
    return realisedPnl;
  }
}
