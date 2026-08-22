import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/app/page_transitions.dart';
import 'package:trading_app/app/widgets/modern_bottom_nav.dart';
import 'package:trading_app/features/market/presentation/dashboard_screen.dart';
import 'package:trading_app/features/market/presentation/live_prices_screen.dart';
import 'package:trading_app/features/market/presentation/stock_detail_screen.dart';
import 'package:trading_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:trading_app/features/portfolio/presentation/holdings_screen.dart';
import 'package:trading_app/features/settings/presentation/debug_settings_screen.dart';
import 'package:trading_app/features/trading/domain/fill.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';
import 'package:trading_app/features/trading/presentation/confirmation_screen.dart';
import 'package:trading_app/features/trading/presentation/ticket_screen.dart';
import 'package:trading_app/features/watchlist/presentation/watchlist_detail_screen.dart';
import 'package:trading_app/features/watchlist/presentation/watchlists_screen.dart';

final onboardingDoneProvider = StateProvider<bool>((ref) {
  return ref.watch(appBootstrapProvider).requireValue.onboardingDone;
});

final _routerRefreshProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier(0);
  ref.listen<bool>(onboardingDoneProvider, (_, _) {
    notifier.value++;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(_routerRefreshProvider);

  return GoRouter(
    initialLocation: ref.read(onboardingDoneProvider) ? '/home' : '/onboarding',
    refreshListenable: refresh,
    redirect: (context, state) {
      final done = ref.read(onboardingDoneProvider);
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!done && !onOnboarding) return '/onboarding';
      if (done && onOnboarding) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _RootShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/watchlists',
                builder: (context, state) => const WatchlistsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    pageBuilder: (context, state) => fadeSlideUpPage(
                      state: state,
                      child: WatchlistDetailScreen(
                        watchlistId: state.pathParameters['id']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/holdings',
                builder: (context, state) => const HoldingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/stock/:symbol',
        pageBuilder: (context, state) => fadeSlideUpPage(
          state: state,
          child: StockDetailScreen(symbol: state.pathParameters['symbol']!),
        ),
      ),
      GoRoute(
        path: '/prices',
        pageBuilder: (context, state) =>
            fadeSlideUpPage(state: state, child: const LivePricesScreen()),
      ),
      GoRoute(
        path: '/ticket/:symbol',
        pageBuilder: (context, state) {
          final symbol = state.pathParameters['symbol']!;
          final side = state.uri.queryParameters['side'] == 'sell'
              ? OrderSide.sell
              : OrderSide.buy;
          return fadeSlideUpPage(
            state: state,
            child: TicketScreen(symbol: symbol, initialSide: side),
          );
        },
      ),
      GoRoute(
        path: '/confirmation',
        pageBuilder: (context, state) => fadeSlideUpPage(
          state: state,
          child: ConfirmationScreen(fill: state.extra! as Fill),
        ),
      ),
      GoRoute(
        path: '/debug-settings',
        pageBuilder: (context, state) =>
            fadeSlideUpPage(state: state, child: const DebugSettingsScreen()),
      ),
    ],
  );
});

class _RootShell extends StatelessWidget {
  const _RootShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static final _tabs = [
    ModernTabItem(
      label: AppStrings.tabExplore,
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    ModernTabItem(
      label: AppStrings.tabWatchlists,
      icon: Icons.star_outline_rounded,
      activeIcon: Icons.star_rounded,
    ),
    ModernTabItem(
      label: AppStrings.tabHoldings,
      icon: Icons.pie_chart_outline_rounded,
      activeIcon: Icons.pie_chart_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          Expanded(child: navigationShell),
          ModernBottomNav(
            currentIndex: navigationShell.currentIndex,
            items: _tabs,
            onTap: (i) => navigationShell.goBranch(
              i,
              initialLocation: i == navigationShell.currentIndex,
            ),
          ),
        ],
      ),
    );
  }
}
