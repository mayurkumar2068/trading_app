import 'dart:async';

import 'key_value_store.dart';

/// Coalesces rapid writes to the same key into a single write, 300ms
/// after the last call — a drag-reorder gesture writes once, not once
/// per frame.
///
/// UI state must be updated optimistically in memory *before* calling
/// [write] — this class only protects the disk write, never the
/// in-memory state the UI reads from.
class DebouncedWriter {
  DebouncedWriter(
    this._store, {
    this.debounce = const Duration(milliseconds: 300),
  });

  final KeyValueStore _store;
  final Duration debounce;

  final Map<String, Timer> _timers = {};
  final Map<String, String> _pending = {};

  /// Schedules [value] to be written to [key] after the debounce window.
  /// A call for the same key before the window elapses replaces the
  /// pending value and restarts the timer.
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

  /// Immediately writes any pending values, bypassing the debounce
  /// window. Call this on `AppLifecycleState.paused` so a kill during
  /// the debounce window can't lose data.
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
