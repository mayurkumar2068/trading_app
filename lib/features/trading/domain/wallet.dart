import 'package:trading_app/core/money.dart';

/// Cash balance. Seeded at ₹10,00,000 on first run.
class Wallet {
  const Wallet({required this.balance});

  final Money balance;

  Wallet copyWith({Money? balance}) => Wallet(balance: balance ?? this.balance);

  Map<String, dynamic> toJson() => {'balancePaise': balance.paise};

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(balance: Money(json['balancePaise'] as int));
  }

  @override
  bool operator ==(Object other) => other is Wallet && other.balance == balance;

  @override
  int get hashCode => balance.hashCode;
}
