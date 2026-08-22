import 'package:trading_app/core/money.dart';

class PortfolioSummary {
  const PortfolioSummary({
    required this.totalInvested,
    required this.currentValue,
  });

  static const empty = PortfolioSummary(
    totalInvested: Money.zero,
    currentValue: Money.zero,
  );

  final Money totalInvested;
  final Money currentValue;

  Money get totalPnl => currentValue - totalInvested;

  double get pnlPct =>
      totalInvested.isZero ? 0 : totalPnl.paise / totalInvested.paise * 100;
}
