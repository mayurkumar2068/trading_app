import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/features/market/application/market_providers.dart';

class TradingApp extends ConsumerWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(appBootstrapProvider);
    return bootstrap.when(
      data: (_) => const _TradingAppShell(),
      loading: () => const _SplashApp(),
      error: (error, _) => _SplashApp(error: error.toString()),
    );
  }
}

class _SplashApp extends StatelessWidget {
  const _SplashApp({this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Failed to start: $error'),
                ),
        ),
      ),
    );
  }
}

/// Owns the `AppLifecycleListener`-equivalent wiring: pause the feed on
/// `paused`, catch it up on `resumed`, and flush any debounced writes
/// before the process can be killed. In-app navigation needs none of
/// this — the feed never belonged to a widget.
class _TradingAppShell extends ConsumerStatefulWidget {
  const _TradingAppShell();

  @override
  ConsumerState<_TradingAppShell> createState() => _TradingAppShellState();
}

class _TradingAppShellState extends ConsumerState<_TradingAppShell> with WidgetsBindingObserver {
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final snapshotNotifier = ref.read(marketSnapshotProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
        _pausedAt = DateTime.now();
        snapshotNotifier.pauseFeed();
        ref.read(debouncedWriterProvider).flushAll();
      case AppLifecycleState.resumed:
        final elapsed = _pausedAt == null ? Duration.zero : DateTime.now().difference(_pausedAt!);
        snapshotNotifier.resumeFeed(elapsed);
        _pausedAt = null;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Trading App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
