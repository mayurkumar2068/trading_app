class Money implements Comparable<Money> {
  const Money(this.paise);

  static const zero = Money(0);

  final int paise;

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);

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
