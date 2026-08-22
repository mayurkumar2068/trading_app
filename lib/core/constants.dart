import 'money.dart';

class SeedStock {
  const SeedStock(this.symbol, this.name, this.openPaise);

  final String symbol;
  final String name;
  final int openPaise;

  Money get open => Money(openPaise);
}

const List<SeedStock> kSeedStocks = [
  SeedStock('RELIANCE', 'Reliance Industries', 285050),
  SeedStock('TCS', 'Tata Consultancy', 384025),
  SeedStock('INFY', 'Infosys Ltd', 178560),
  SeedStock('HDFCBANK', 'HDFC Bank', 165030),
  SeedStock('ICICIBANK', 'ICICI Bank', 121075),
  SeedStock('SBIN', 'State Bank of India', 82040),
  SeedStock('ITC', 'ITC Ltd', 45080),
  SeedStock('LT', 'Larsen & Toubro', 359015),
  SeedStock('BHARTIARTL', 'Bharti Airtel', 154020),
  SeedStock('AXISBANK', 'Axis Bank', 112800),
];

const List<String> kSymbols = [
  'RELIANCE',
  'TCS',
  'INFY',
  'HDFCBANK',
  'ICICIBANK',
  'SBIN',
  'ITC',
  'LT',
  'BHARTIARTL',
  'AXISBANK',
];

const double kTickDriftMu = 0.0005;
const double kTickVolatilitySigma = 0.0012;

const double kPriceBandFraction = 0.20;
const int kPriceFloorPaise = 100;

const Duration kSchedulerTick = Duration(milliseconds: 50);

const double kDefaultTicksPerSecondPerStock = 2.0;
const List<double> kTickRatePresets = [1, 5, 10];

const Money kSeedWalletBalance = Money(1000000 * 100);

const int kSchemaVersion = 2;

final Map<String, SeedStock> kSeedStocksBySymbol = {
  for (final s in kSeedStocks) s.symbol: s,
};

SeedStock stockFor(String symbol) => kSeedStocksBySymbol[symbol]!;
