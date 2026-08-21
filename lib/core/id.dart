import 'dart:math';

/// Local, non-cryptographic unique id generator. No `uuid` dependency:
/// these ids are only ever compared to each other within this app
/// (watchlist ids, order ids) — never exposed externally — so timestamp
/// + random suffix is sufficient and keeps the dependency list short.
final _random = Random();

String newId() {
  final ts = DateTime.now().microsecondsSinceEpoch;
  final suffix = _random.nextInt(1 << 32);
  return '$ts-$suffix';
}
