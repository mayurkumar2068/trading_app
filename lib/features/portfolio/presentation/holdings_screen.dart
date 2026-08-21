import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/direction_pill.dart';
import 'package:trading_app/app/widgets/empty_icon.dart';
import 'package:trading_app/app/widgets/fade_slide_in.dart';
import 'package:trading_app/app/widgets/pressable_scale.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/formatters.dart';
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
        actions: [
          const _SortMenu(),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: symbols.isEmpty
          ? _EmptyHoldings(onBrowse: () => context.go('/prices'))
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
              children: [
                const SummaryHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${symbols.length} holding${symbols.length == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      for (final (index, symbol) in symbols.indexed) ...[
                        FadeSlideIn(
                          key: ValueKey(symbol),
                          delay: Duration(milliseconds: 40 * index),
                          child: _HoldingRow(symbol: symbol),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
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
      icon: const Icon(Icons.swap_vert_rounded),
      tooltip: 'Sort',
      initialValue: current,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      onSelected: (key) =>
          ref.read(holdingSortKeyProvider.notifier).state = key,
      itemBuilder: (context) => const [
        PopupMenuItem(value: HoldingSortKey.pnl, child: Text('Sort by P&L')),
        PopupMenuItem(
          value: HoldingSortKey.symbol,
          child: Text('Sort by symbol'),
        ),
        PopupMenuItem(
          value: HoldingSortKey.currentValue,
          child: Text('Sort by current value'),
        ),
      ],
    );
  }
}

/// Resolves its own [HoldingView] by symbol via `.select`, exactly like
/// the market feature's price cells — a row's values update every frame
/// without the list around it rebuilding.
class _HoldingRow extends ConsumerWidget {
  const _HoldingRow({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(holdingViewProvider(symbol));
    if (view == null) return const SizedBox.shrink();

    return RepaintBoundary(
      child: PressableScale(
        onTap: () => context.push('/ticket/$symbol?side=sell'),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SymbolAvatar(symbol: symbol),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        symbol,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${view.holding.qty} sh · avg ${AppFormatters.money(view.holding.avgCost)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppFormatters.money(view.currentValue),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    DirectionPill(
                      change: view.pnl,
                      changePct: view.pnlPct,
                      dense: true,
                    ),
                  ],
                ),
              ],
            ),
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
            const EmptyIcon(icon: Icons.pie_chart_rounded),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'No holdings yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Buy a stock to see it appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.icon(
              onPressed: onBrowse,
              icon: const Icon(Icons.trending_up_rounded),
              label: const Text('Browse live prices'),
            ),
          ],
        ),
      ),
    );
  }
}
