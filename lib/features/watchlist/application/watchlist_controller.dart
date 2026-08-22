import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/id.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';

final watchlistControllerProvider =
    NotifierProvider<WatchlistController, List<Watchlist>>(
      WatchlistController.new,
    );

class WatchlistController extends Notifier<List<Watchlist>> {
  @override
  List<Watchlist> build() {
    // appBootstrapProvider is resolved before the splash gate lets any
    // screen that reaches this controller build, so `.requireValue` is
    // safe here.
    return ref.watch(appBootstrapProvider).requireValue.watchlists;
  }

  void _commit(List<Watchlist> next) {
    state = next;
    ref.read(watchlistRepositoryProvider).save(next);
  }

  void create(String name) {
    createWithSymbols(name, const []);
  }

  /// Creates a watchlist and returns its id, or null if [name] is blank.
  String? createWithSymbols(String name, List<String> symbols) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final id = newId();
    _commit([
      ...state,
      Watchlist(id: id, name: trimmed, symbols: symbols),
    ]);
    return id;
  }

  /// Next unused default name: Watchlist 1, Watchlist 2, …
  String suggestName() {
    for (var i = 1; i < 1000; i++) {
      final candidate = AppStrings.defaultWatchlistName(i);
      if (!state.any((w) => w.name == candidate)) return candidate;
    }
    return AppStrings.defaultWatchlistName(state.length + 1);
  }

  /// Returns false (and leaves state unchanged) if [name] is blank —
  /// callers surface that as an inline validation error.
  bool rename(String id, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    _commit([
      for (final w in state)
        if (w.id == id) w.copyWith(name: trimmed) else w,
    ]);
    return true;
  }

  void delete(String id) {
    _commit(state.where((w) => w.id != id).toList());
  }

  void addSymbol(String watchlistId, String symbol) {
    _commit([
      for (final w in state)
        if (w.id == watchlistId && !w.symbols.contains(symbol))
          w.copyWith(symbols: [...w.symbols, symbol])
        else
          w,
    ]);
  }

  void removeSymbol(String watchlistId, String symbol) {
    _commit([
      for (final w in state)
        if (w.id == watchlistId)
          w.copyWith(symbols: w.symbols.where((s) => s != symbol).toList())
        else
          w,
    ]);
  }

  void reorderSymbols(String watchlistId, int oldIndex, int newIndex) {
    _commit([
      for (final w in state)
        if (w.id == watchlistId)
          w.copyWith(symbols: _reordered(w.symbols, oldIndex, newIndex))
        else
          w,
    ]);
  }

  List<String> _reordered(List<String> symbols, int oldIndex, int newIndex) {
    final next = [...symbols];
    if (newIndex > oldIndex) newIndex -= 1;
    final symbol = next.removeAt(oldIndex);
    next.insert(newIndex, symbol);
    return next;
  }
}
