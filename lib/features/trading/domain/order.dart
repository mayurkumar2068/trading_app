import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';

/// An immutable record of a filled order. There are no pending/rejected
/// states in this app — every order that reaches [OrderRepository] has
/// already passed validation and executed.
class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.qty,
    required this.priceAtFill,
    required this.value,
    required this.timestamp,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int qty;
  final Money priceAtFill;
  final Money value;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'qty': qty,
        'priceAtFillPaise': priceAtFill.paise,
        'valuePaise': value.paise,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.fromJson(json['side'] as String),
      qty: json['qty'] as int,
      priceAtFill: Money(json['priceAtFillPaise'] as int),
      value: Money(json['valuePaise'] as int),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
