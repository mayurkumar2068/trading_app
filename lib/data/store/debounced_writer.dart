import 'dart:async';

import 'key_value_store.dart';

class DebouncedWriter {
  DebouncedWriter(
    this._store, {
    this.debounce = const Duration(milliseconds: 300),
  });

  final KeyValueStore _store;
  final Duration debounce;

  final Map<String, Timer> _timers = {};
  final Map<String, String> _pending = {};

  void write(String key, String value) {
    _pending[key] = value;
    _timers[key]?.cancel();
    _timers[key] = Timer(debounce, () => _flushKey(key));
  }

  Future<void> _flushKey(String key) async {
    _timers.remove(key);
    final value = _pending.remove(key);
    if (value != null) {
      await _store.write(key, value);
    }
  }

  Future<void> flushAll() async {
    final keys = _pending.keys.toList();
    for (final key in keys) {
      _timers.remove(key)?.cancel();
      final value = _pending.remove(key);
      if (value != null) {
        await _store.write(key, value);
      }
    }
  }

  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
