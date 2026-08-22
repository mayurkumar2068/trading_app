import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';

/// Result of a successfully executed order — what the confirmation
/// screen renders.
class Fill {
  const Fill({
    required this.id,
    required this.filledAt,
    required this.symbol,
    required this.side,
    required this.qty,
    required this.priceAtFill,
    required this.value,
    required this.newBalance,
  });

  final String id;
  final DateTime filledAt;
  final String symbol;
  final OrderSide side;
  final int qty;
  final Money priceAtFill;
  final Money value;
  final Money newBalance;
}
