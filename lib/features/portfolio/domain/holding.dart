import 'package:trading_app/core/money.dart';

class Holding {
  const Holding({
    required this.symbol,
    required this.qty,
    required this.totalCost,
  });

  final String symbol;
  final int qty;
  final Money totalCost;

  Money get avgCost => qty == 0 ? Money.zero : Money(totalCost.paise ~/ qty);

  Holding copyWith({int? qty, Money? totalCost}) {
    return Holding(
      symbol: symbol,
      qty: qty ?? this.qty,
      totalCost: totalCost ?? this.totalCost,
    );
  }

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'qty': qty,
    'totalCostPaise': totalCost.paise,
  };

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      qty: json['qty'] as int,
      totalCost: Money(json['totalCostPaise'] as int),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Holding &&
        other.symbol == symbol &&
        other.qty == qty &&
        other.totalCost == totalCost;
  }

  @override
  int get hashCode => Object.hash(symbol, qty, totalCost);
}
