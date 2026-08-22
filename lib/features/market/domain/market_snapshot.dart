import 'package:trading_app/features/market/domain/quote.dart';

class MarketSnapshot {
  const MarketSnapshot({required this.quotes, required this.frameId});

  final Map<String, Quote> quotes;

  final int frameId;

  static const empty = MarketSnapshot(quotes: {}, frameId: 0);
}
