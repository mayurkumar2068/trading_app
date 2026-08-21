import 'package:trading_app/core/money.dart';

/// Aggregate header figures. Always derived from the *same* frame
/// snapshot the rows render, so "summary equals sum of rows" holds by
/// construction, every frame — never computed from a separately-read
/// price source.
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
