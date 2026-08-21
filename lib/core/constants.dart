import 'money.dart';

/// Static seed data for the simulated market. Ten NSE-style large caps,
/// picked for a spread of price magnitudes (₹450 to ₹3900) so the UI is
/// exercised across different digit counts and rounding behaviour.
class SeedStock {
  const SeedStock(this.symbol, this.name, this.openPaise);

  final String symbol;
  final String name;
  final int openPaise;

  Money get open => Money(openPaise);
}

const List<SeedStock> kSeedStocks = [
  SeedStock('RELIA', 'Relia Industries', 285050),
  SeedStock('TCSOF', 'TCS Software', 384025),
  SeedStock('HDFCB', 'HDFC Bankcorp', 165030),
  SeedStock('INFOS', 'Infosoft Ltd', 178560),
  SeedStock('ICICB', 'ICICI Banking', 121075),
  SeedStock('BHARTI', 'Bharti Telecom', 154020),
  SeedStock('ITCLT', 'ITC Consumer', 45080),
  SeedStock('SBINB', 'SBI National Bank', 82040),
  SeedStock('LTIMD', 'LTI Digital', 590015),
  SeedStock('MARUT', 'Maruti Motors', 1128000),
];

const List<String> kSymbols = [
  'RELIA',
  'TCSOF',
  'HDFCB',
  'INFOS',
  'ICICB',
  'BHARTI',
  'ITCLT',
  'SBINB',
  'LTIMD',
  'MARUT',
];

/// Tick engine tuning. Per-tick drift and volatility chosen so moves look
/// like a real tape rather than noise (0.02%-0.15% typical per tick).
const double kTickDriftMu = 0.0005; // slight upward drift, mean
const double kTickVolatilitySigma = 0.0012; // gaussian std dev

/// Guard rails so a long-running random walk can't drift to absurdity.
const double kPriceBandFraction = 0.20; // +-20% of day's open
const int kPriceFloorPaise = 100; // hard floor, ₹1

/// One scheduler timer fires at this cadence; each fire computes how many
/// symbol-ticks to emit this period from the configured rate.
const Duration kSchedulerTick = Duration(milliseconds: 50);

/// Default simulated tick rate: ticks per second, per stock.
const double kDefaultTicksPerSecondPerStock = 2.0;
const List<double> kTickRatePresets = [1, 5, 10];

/// Wallet seed balance on first run: ₹10,00,000.
const Money kSeedWalletBalance = Money(1000000 * 100);

const int kSchemaVersion = 1;

final Map<String, SeedStock> kSeedStocksBySymbol = {
  for (final s in kSeedStocks) s.symbol: s,
};

SeedStock stockFor(String symbol) => kSeedStocksBySymbol[symbol]!;
