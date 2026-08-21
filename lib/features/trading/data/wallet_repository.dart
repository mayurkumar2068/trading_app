import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/data/store/debounced_writer.dart';
import 'package:trading_app/data/store/key_value_store.dart';
import 'package:trading_app/data/store/schema.dart';
import 'package:trading_app/features/trading/domain/wallet.dart';

abstract class WalletRepository {
  Future<Wallet> load();
  void save(Wallet wallet);
}

class PrefsWalletRepository implements WalletRepository {
  PrefsWalletRepository(this._store, this._writer);

  final KeyValueStore _store;
  final DebouncedWriter _writer;

  @override
  Future<Wallet> load() async {
    final raw = await _store.read(StorageKeys.wallet);
    if (raw == null) return const Wallet(balance: kSeedWalletBalance);
    try {
      return Wallet.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e, st) {
      debugPrint('WalletRepository: failed to parse wallet ($e)\n$st');
      return const Wallet(balance: kSeedWalletBalance);
    }
  }

  @override
  void save(Wallet wallet) {
    _writer.write(StorageKeys.wallet, jsonEncode(wallet.toJson()));
  }
}
