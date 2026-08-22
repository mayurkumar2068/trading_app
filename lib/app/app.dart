import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/app/motion.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/features/market/application/market_providers.dart';

/// Holds the splash until bootstrap finishes *and* the brand beat plays.
final splashReadyProvider = FutureProvider<BootstrapData>((ref) async {
  final bootstrapFuture = ref.watch(appBootstrapProvider.future);
  final results = await Future.wait<Object?>([
    bootstrapFuture,
    Future<void>.delayed(AppMotion.splashMinVisible),
  ]);
  return results.first as BootstrapData;
});

class TradingApp extends ConsumerWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final splash = ref.watch(splashReadyProvider);
    return splash.when(
      data: (_) => const _TradingAppShell(),
      loading: () => const _SplashApp(),
      error: (error, _) => _SplashApp(error: error.toString()),
    );
  }
}

/// Groww-like splash: clean white (or dark ink) field, green mark, light
/// progress — easy to read on camera without a heavy full-bleed gradient.
class _SplashApp extends StatefulWidget {
  const _SplashApp({this.error});

  final String? error;

  @override
  State<_SplashApp> createState() => _SplashAppState();
}

class _SplashAppState extends State<_SplashApp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: AppMotion.splashEnter,
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final markScale = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0, 0.55, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0, 0.5, curve: Curves.easeOut),
    );
    final titleFade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
    );
    final metaFade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.55, 1, curve: Curves.easeOut),
    );

    final bg = isDark ? AppColors.surfaceDark : Colors.white;
    final ink = isDark ? Colors.white : AppColors.ink;
    final muted = isDark ? AppColors.flatDark : AppColors.inkMuted;

    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: fade,
                  child: ScaleTransition(
                    scale: markScale,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: const Icon(
                        Icons.candlestick_chart_rounded,
                        color: AppColors.brandDeep,
                        size: 44,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                FadeTransition(
                  opacity: titleFade,
                  child: Text(
                    AppStrings.appName,
                    style: TextStyle(
                      color: ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FadeTransition(
                  opacity: titleFade,
                  child: Text(
                    AppStrings.appTagline,
                    style: TextStyle(
                      color: muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                if (widget.error == null)
                  FadeTransition(
                    opacity: metaFade,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
                      child: SizedBox(
                        width: 120,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: const LinearProgressIndicator(
                            minHeight: 3,
                            backgroundColor: AppColors.brandSoft,
                            color: AppColors.brandDeep,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xxxl,
                      0,
                      AppSpacing.xxxl,
                      AppSpacing.xxxl,
                    ),
                    child: Text(
                      AppStrings.bootstrapFailed(widget.error!),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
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
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
