import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/domain/quote.dart';
import 'package:trading_app/features/portfolio/application/sort_providers.dart';
import 'package:trading_app/features/portfolio/presentation/summary_header.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = ref.watch(sortedHoldingSymbolsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Holdings'),
        actions: [_SortMenu()],
      ),
      body: symbols.isEmpty
          ? _EmptyHoldings(onBrowse: () => context.go('/prices'))
          : Column(
              children: [
                const SummaryHeader(),
                Expanded(
                  child: ListView.builder(
                    itemCount: symbols.length,
                    itemExtent: 76,
                    itemBuilder: (context, index) => _HoldingRow(
                      key: ValueKey(symbols[index]),
                      symbol: symbols[index],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(holdingSortKeyProvider);
    return PopupMenuButton<HoldingSortKey>(
      icon: const Icon(Icons.sort),
      initialValue: current,
      onSelected: (key) => ref.read(holdingSortKeyProvider.notifier).state = key,
      itemBuilder: (context) => const [
        PopupMenuItem(value: HoldingSortKey.pnl, child: Text('P&L')),
        PopupMenuItem(value: HoldingSortKey.symbol, child: Text('Symbol')),
        PopupMenuItem(value: HoldingSortKey.currentValue, child: Text('Current value')),
      ],
    );
  }
}

/// Resolves its own [HoldingView] by symbol via `.select`, exactly like
/// the market feature's price cells — a row's values update every frame
/// without the list around it rebuilding.
class _HoldingRow extends ConsumerWidget {
  const _HoldingRow({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(holdingViewProvider(symbol));
    if (view == null) return const SizedBox.shrink();

    final pnlColor = view.pnl.isNegative
        ? AppColors.loss
        : (view.pnl.isPositive ? AppColors.gain : AppColors.flat);
    final direction = view.pnl.isNegative
        ? Direction.down
        : (view.pnl.isPositive ? Direction.up : Direction.flat);

    return RepaintBoundary(
      child: InkWell(
        onTap: () => context.push('/ticket/$symbol?side=sell'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '${view.holding.qty} @ ${AppFormatters.money(view.holding.avgCost)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppFormatters.money(view.currentValue)),
                  Text(
                    '${direction == Direction.up ? '▲' : direction == Direction.down ? '▼' : ''} '
                    '${AppFormatters.signedMoney(view.pnl)} (${AppFormatters.percent(view.pnlPct)})',
                    style: TextStyle(color: pnlColor, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHoldings extends StatelessWidget {
  const _EmptyHoldings({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pie_chart_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('No holdings yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text('Buy a stock to see it appear here.', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onBrowse,
              icon: const Icon(Icons.trending_up),
              label: const Text('Browse live prices'),
            ),
          ],
        ),
      ),
    );
  }
}
