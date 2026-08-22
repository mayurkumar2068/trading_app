import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/data/store/debounced_writer.dart';
import 'package:trading_app/data/store/key_value_store.dart';
import 'package:trading_app/data/store/prefs_store.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/data/store/schema.dart';
import 'package:trading_app/features/portfolio/data/holdings_repository.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';
import 'package:trading_app/features/trading/data/order_repository.dart';
import 'package:trading_app/features/trading/data/wallet_repository.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/wallet.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';

/// Overridden in `main()` with the real instance obtained via
/// `SharedPreferences.getInstance()`.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden at app startup',
  );
});

final keyValueStoreProvider = Provider<KeyValueStore>((ref) {
  return PrefsStore(ref.watch(sharedPreferencesProvider));
});

/// One writer shared by every repository so `flushAll()` on
/// `AppLifecycleState.paused` flushes all pending writes together.
final debouncedWriterProvider = Provider<DebouncedWriter>((ref) {
  final writer = DebouncedWriter(ref.watch(keyValueStoreProvider));
  ref.onDispose(writer.dispose);
  return writer;
});

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return PrefsWatchlistRepository(
    ref.watch(keyValueStoreProvider),
    ref.watch(debouncedWriterProvider),
  );
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return PrefsWalletRepository(
    ref.watch(keyValueStoreProvider),
    ref.watch(debouncedWriterProvider),
  );
});

final holdingsRepositoryProvider = Provider<HoldingsRepository>((ref) {
  return PrefsHoldingsRepository(
    ref.watch(keyValueStoreProvider),
    ref.watch(debouncedWriterProvider),
  );
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return PrefsOrderRepository(
    ref.watch(keyValueStoreProvider),
    ref.watch(debouncedWriterProvider),
  );
});

/// Everything read from disk once at startup, gating a splash screen.
/// Downstream feature controllers read from this rather than loading
/// lazily per screen.
class BootstrapData {
  const BootstrapData({
    required this.watchlists,
    required this.wallet,
    required this.holdings,
    required this.orders,
    required this.onboardingDone,
    required this.sellTpin,
  });

  final List<Watchlist> watchlists;
  final Wallet wallet;
  final List<Holding> holdings;
  final List<Order> orders;
  final bool onboardingDone;
  final String sellTpin;
}

final appBootstrapProvider = FutureProvider<BootstrapData>((ref) async {
  final kv = ref.watch(keyValueStoreProvider);

  final schemaRaw = await kv.read(StorageKeys.schemaVersion);
  final currentVersion = schemaRaw != null ? (int.tryParse(schemaRaw) ?? 0) : 0;
  // v1 → v2: assignment symbol set replaced placeholders — wipe lists that
  // may still reference RELIA / TCSOF / etc.
  await SchemaMigrator([
    () async {}, // 0 → 1 (noop placeholder for the original schema)
    () async {
      await kv.write(StorageKeys.watchlists, '[]');
      await kv.write(StorageKeys.holdings, '[]');
      await kv.write(StorageKeys.orders, '[]');
    },
  ]).migrate(fromVersion: currentVersion);
  if (currentVersion < kSchemaVersion) {
    await kv.write(StorageKeys.schemaVersion, '$kSchemaVersion');
  }

  final watchlists = await ref.watch(watchlistRepositoryProvider).load();
  final wallet = await ref.watch(walletRepositoryProvider).load();
  final holdings = await ref.watch(holdingsRepositoryProvider).load();
  final orders = await ref.watch(orderRepositoryProvider).load();
  final onboardingRaw = await kv.read(StorageKeys.onboardingDone);
  final sellTpinRaw = await kv.read(StorageKeys.sellTpin);
  final sellTpin = _readSellTpin(sellTpinRaw);

  return BootstrapData(
    watchlists: watchlists,
    wallet: wallet,
    holdings: holdings,
    orders: orders,
    onboardingDone: onboardingRaw == '1',
    sellTpin: sellTpin,
  );
});

String _readSellTpin(String? raw) {
  if (raw != null &&
      raw.length == 4 &&
      RegExp(r'^\d{4}$').hasMatch(raw)) {
    return raw;
  }
  return AppStrings.defaultTpin;
}
