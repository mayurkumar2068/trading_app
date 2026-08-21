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

/// The bootstrap read (`SharedPreferences` + a handful of JSON blobs)
/// resolves in a handful of milliseconds, so this is rarely on screen
/// for long — but it's the first thing a cold launch renders, so it
/// still gets the same brand treatment as everywhere else rather than a
/// bare spinner.
class _SplashApp extends StatefulWidget {
  const _SplashApp({this.error});

  final String? error;

  @override
  State<_SplashApp> createState() => _SplashAppState();
}

class _SplashAppState extends State<_SplashApp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    final fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
    );

    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF1E1B4B), Color(0xFF0B0E14)]
                  : const [Color(0xFF4F46E5), Color(0xFF6366F1)],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: scaleAnim,
                  child: FadeTransition(
                    opacity: fadeAnim,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: const Icon(
                        Icons.candlestick_chart_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeTransition(
                  opacity: fadeAnim,
                  child: const Text(
                    'Trading App',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                if (widget.error == null)
                  FadeTransition(
                    opacity: fadeAnim,
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation(
                          Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxxl,
                    ),
                    child: Text(
                      'Failed to start: ${widget.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
              ],
            ),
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

class _TradingAppShellState extends ConsumerState<_TradingAppShell>
    with WidgetsBindingObserver {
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
        final elapsed = _pausedAt == null
            ? Duration.zero
            : DateTime.now().difference(_pausedAt!);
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
