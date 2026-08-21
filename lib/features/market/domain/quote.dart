import 'package:trading_app/core/money.dart';

enum Direction { up, down, flat }

/// A single symbol's current market state.
///
/// Value equality is deliberate: it is what makes
/// `ref.watch(provider.select(...))` short-circuit — a row whose symbol
/// didn't tick this frame does not rebuild, because its [Quote] compares
/// equal to the previous one.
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

  /// Monotonically increasing per-symbol tick counter. [FlashBox] retriggers
  /// its animation when this changes, which is how "flash on update" is
  /// distinguished from "rebuilt for an unrelated reason".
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
