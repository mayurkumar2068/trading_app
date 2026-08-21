import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trading_app/data/store/debounced_writer.dart';
import 'package:trading_app/data/store/key_value_store.dart';
import 'package:trading_app/data/store/schema.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';

abstract class HoldingsRepository {
  Future<List<Holding>> load();
  void save(List<Holding> holdings);
}

class PrefsHoldingsRepository implements HoldingsRepository {
  PrefsHoldingsRepository(this._store, this._writer);

  final KeyValueStore _store;
  final DebouncedWriter _writer;

  @override
  Future<List<Holding>> load() async {
    final raw = await _store.read(StorageKeys.holdings);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Holding.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      debugPrint('HoldingsRepository: failed to parse holdings ($e)\n$st');
      return [];
    }
  }

  @override
  void save(List<Holding> holdings) {
    _writer.write(
      StorageKeys.holdings,
      jsonEncode(holdings.map((h) => h.toJson()).toList()),
    );
  }
}
