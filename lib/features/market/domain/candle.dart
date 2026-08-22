/// One OHLC bar in paise. Built from ticks that fall in the same time bucket.
class CandleBar {
  const CandleBar({
    required this.openPaise,
    required this.highPaise,
    required this.lowPaise,
    required this.closePaise,
    required this.bucketStartMs,
  });

  final int openPaise;
  final int highPaise;
  final int lowPaise;
  final int closePaise;
  final int bucketStartMs;

  bool get isBullish => closePaise >= openPaise;

  CandleBar copyWithClose(int paise) {
    return CandleBar(
      openPaise: openPaise,
      highPaise: paise > highPaise ? paise : highPaise,
      lowPaise: paise < lowPaise ? paise : lowPaise,
      closePaise: paise,
      bucketStartMs: bucketStartMs,
    );
  }
}
