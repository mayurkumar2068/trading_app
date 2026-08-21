/// Money in Indian paise. 1 rupee = 100 paise.
///
/// All money in this app is represented as an integer number of paise.
/// There is no `double` money and no `decimal` package: `qty * ltp` is
/// exact integer math, so there is no float drift to accumulate across
/// thousands of ticks and trades.
///
/// Percentages are computed as `double` only at the formatting boundary
/// (see [core/formatters.dart]), where the imprecision is invisible.
class Money implements Comparable<Money> {
  const Money(this.paise);

  static const zero = Money(0);

  final int paise;

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);

  /// Exact: [qty] is an int, so there is no rounding.
  Money operator *(int qty) => Money(paise * qty);

  Money operator -() => Money(-paise);

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;
  bool get isZero => paise == 0;

  Money abs() => Money(paise.abs());

  /// Fraction of this money as a double. Display-only — never feed the
  /// result back into a [Money] value.
  double fractionOf(Money whole) {
    if (whole.paise == 0) return 0;
    return paise / whole.paise;
  }

  double get rupees => paise / 100;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => 'Money($paise paise)';
}
