import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/data/store/schema.dart';

/// User-configurable 4-digit sell TPIN. Defaults to [defaultPin] until set.
class TpinController extends Notifier<String> {
  static const defaultPin = AppStrings.defaultTpin;

  @override
  String build() {
    return ref.watch(appBootstrapProvider).requireValue.sellTpin;
  }

  Future<bool> updatePin(String pin) async {
    final trimmed = pin.trim();
    if (!tpinFormatValid(trimmed)) return false;
    await ref.read(keyValueStoreProvider).write(StorageKeys.sellTpin, trimmed);
    state = trimmed;
    return true;
  }

  bool matches(String entered) => entered.trim() == state;
}

final tpinControllerProvider = NotifierProvider<TpinController, String>(
  TpinController.new,
);

bool isTpinValid(String entered, String expected) =>
    entered.trim() == expected.trim();

bool tpinFormatValid(String pin) {
  final trimmed = pin.trim();
  return trimmed.length == 4 && RegExp(r'^\d{4}$').hasMatch(trimmed);
}

String maskedTpin(String pin) => '••${pin.substring(2)}';
