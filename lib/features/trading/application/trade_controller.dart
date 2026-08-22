import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/failures.dart';
import 'package:trading_app/core/id.dart';
import 'package:trading_app/core/result.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/portfolio/application/holdings_controller.dart';
import 'package:trading_app/features/trading/application/orders_controller.dart';
import 'package:trading_app/features/trading/application/wallet_controller.dart';
import 'package:trading_app/features/trading/domain/fill.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';
import 'package:trading_app/features/trading/domain/order_validator.dart';

final tradeControllerProvider = Provider<TradeController>(
  (ref) => TradeController(ref),
);

/// The atomic execute path. Prices are moving while the ticket is open,
/// so submission must not read the price twice — one read of
/// `feed.latest` feeds both validation and the fill, so there is no
/// "validated at ₹100, filled at ₹102, balance went negative" race.
class TradeController {
  TradeController(this._ref);

  final Ref _ref;
  final _validator = const OrderValidator();

  Result<Fill, AppFailure> submit({
    required String symbol,
    required OrderSide side,
    required int qty,
  }) {
    final feed = _ref.read(marketFeedProvider);
    final quote = feed.latest[symbol];
    if (quote == null) {
      return const Result.failure(NotFoundFailure(AppStrings.unknownSymbol));
    }
    final ltp =
        quote.ltp; // ONE authoritative read — not the throttled UI snapshot

    final wallet = _ref.read(walletControllerProvider);
    final holdings = _ref.read(holdingsControllerProvider.notifier);
    final holding = holdings.holdingFor(symbol);

    final validation = _validator.validate(
      side: side,
      qty: qty,
      ltp: ltp,
      wallet: wallet,
      holding: holding,
      symbol: symbol,
    );
    if (validation.isFailure) {
      return Result.failure(validation.failureOrNull!);
    }

    final value = ltp * qty;
    final walletController = _ref.read(walletControllerProvider.notifier);

    if (side == OrderSide.buy) {
      walletController.debit(value);
      holdings.applyBuy(symbol, qty, ltp);
    } else {
      walletController.credit(value);
      holdings.applySell(symbol, qty, ltp);
    }

    final orderId = newId();
    final filledAt = DateTime.now();
    _ref.read(ordersControllerProvider.notifier).append(
          Order(
            id: orderId,
            symbol: symbol,
            side: side,
            qty: qty,
            priceAtFill: ltp,
            value: value,
            timestamp: filledAt,
          ),
        );

    final newBalance = _ref.read(walletControllerProvider).balance;
    return Result.success(
      Fill(
        id: orderId,
        filledAt: filledAt,
        symbol: symbol,
        side: side,
        qty: qty,
        priceAtFill: ltp,
        value: value,
        newBalance: newBalance,
      ),
    );
  }
}
