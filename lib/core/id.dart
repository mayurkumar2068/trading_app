import 'dart:math';

final _random = Random();

String newId() {
  final ts = DateTime.now().microsecondsSinceEpoch;
  final suffix = _random.nextInt(1 << 32);
  return '$ts-$suffix';
}
