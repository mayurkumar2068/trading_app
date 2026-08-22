import 'package:trading_app/core/money.dart';

enum Direction { up, down, flat }

class Quote {
  const Quote({
    required this.symbol,
    required this.name,
    required this.ltp,
    required this.open,
    required this.change,
    required this.changePct,
    required this.direction,
    required this.tickId,
  });

  final String symbol;
  final String name;
  final Money ltp;
  final Money open;
  final Money change;
  final double changePct;
  final Direction direction;

  final int tickId;

  Quote copyWith({
    Money? ltp,
    Money? change,
    double? changePct,
    Direction? direction,
    int? tickId,
  }) {
    return Quote(
      symbol: symbol,
      name: name,
      ltp: ltp ?? this.ltp,
      open: open,
      change: change ?? this.change,
      changePct: changePct ?? this.changePct,
      direction: direction ?? this.direction,
      tickId: tickId ?? this.tickId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Quote &&
        other.symbol == symbol &&
        other.ltp == ltp &&
        other.open == open &&
        other.change == change &&
        other.changePct == changePct &&
        other.direction == direction &&
        other.tickId == tickId;
  }

  @override
  int get hashCode =>
      Object.hash(symbol, ltp, open, change, changePct, direction, tickId);

  @override
  String toString() => 'Quote($symbol ltp=$ltp tick=$tickId)';
}
