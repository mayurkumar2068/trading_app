import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/page_transitions.dart';
import 'package:trading_app/features/market/presentation/live_prices_screen.dart';
import 'package:trading_app/features/portfolio/presentation/holdings_screen.dart';
import 'package:trading_app/features/settings/presentation/debug_settings_screen.dart';
import 'package:trading_app/features/trading/domain/fill.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';
import 'package:trading_app/features/trading/presentation/confirmation_screen.dart';
import 'package:trading_app/features/trading/presentation/ticket_screen.dart';
import 'package:trading_app/features/watchlist/presentation/watchlist_detail_screen.dart';
import 'package:trading_app/features/watchlist/presentation/watchlists_screen.dart';

final routerProvider = Provider<GoRouter>((ref) => _buildRouter());

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/prices',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _RootShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/prices',
                builder: (context, state) => const LivePricesScreen(),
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
}

class _RootShell extends StatelessWidget {
  const _RootShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Prices'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Watchlists'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Holdings'),
        ],
      ),
    );
  }
}
