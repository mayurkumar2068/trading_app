import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trading_app/data/store/debounced_writer.dart';
import 'package:trading_app/data/store/key_value_store.dart';
import 'package:trading_app/data/store/schema.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';

abstract class WatchlistRepository {
  Future<List<Watchlist>> load();

  void save(List<Watchlist> watchlists);
}

class PrefsWatchlistRepository implements WatchlistRepository {
  PrefsWatchlistRepository(this._store, this._writer);

  final KeyValueStore _store;
  final DebouncedWriter _writer;

  @override
  Future<List<Watchlist>> load() async {
    final raw = await _store.read(StorageKeys.watchlists);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Watchlist.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      debugPrint('WatchlistRepository: failed to parse watchlists ($e)\n$st');
      return [];
    }
  }

  @override
  void save(List<Watchlist> watchlists) {
    final json = jsonEncode(watchlists.map((w) => w.toJson()).toList());
    _writer.write(StorageKeys.watchlists, json);
  }
}
