import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_header_icon_button.dart';
import 'package:trading_app/app/widgets/app_page_app_bar.dart';
import 'package:trading_app/app/widgets/app_snackbar.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/watchlist/application/watchlist_controller.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';
import 'package:trading_app/features/watchlist/presentation/symbol_picker_sheet.dart';
import 'package:trading_app/features/watchlist/presentation/widgets/stock_pick_row.dart';

class WatchlistDetailScreen extends ConsumerWidget {
  const WatchlistDetailScreen({super.key, required this.watchlistId});

  final String watchlistId;

  void _toggle(WidgetRef ref, String symbol, bool isAdded) {
    final ctrl = ref.read(watchlistControllerProvider.notifier);
    if (isAdded) {
      ctrl.removeSymbol(watchlistId, symbol);
    } else {
      ctrl.addSymbol(watchlistId, symbol);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistControllerProvider);
    Watchlist? watchlist;
    for (final wl in watchlists) {
      if (wl.id == watchlistId) {
        watchlist = wl;
        break;
      }
    }

    if (watchlist == null) {
      return const Scaffold(
        body: Center(child: Text(AppStrings.watchlistNotFound)),
      );
    }
    final w = watchlist;

    return Scaffold(
      appBar: AppPageAppBar(
        title: w.name,
        actions: [
          AppHeaderIconButton(
            icon: Icons.search_rounded,
            tooltip: AppStrings.searchStocks,
            onPressed: () => SymbolPickerSheet.show(context, watchlistId: w.id),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (w.symbols.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.brand.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Icon(
                        Icons.playlist_add_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.watchlistEmpty,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.watchlistEmptyBody,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: AppStrings.addStocks,
                      onPressed: () =>
                          SymbolPickerSheet.show(context, watchlistId: w.id),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
            ),
          if (w.symbols.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                AppStrings.inYourList,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              buildDefaultDragHandles: false,
              itemCount: w.symbols.length,
              onReorder: (oldIndex, newIndex) {
                ref
                    .read(watchlistControllerProvider.notifier)
                    .reorderSymbols(w.id, oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final symbol = w.symbols[index];
                return Padding(
                  key: ValueKey('order-$symbol'),
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _WatchlistRow(
                    index: index,
                    watchlistId: w.id,
                    symbol: symbol,
                  ),
                );
              },
            ),
            const Divider(
              height: 1,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(
              AppStrings.allStocks,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xxxl,
              ),
              itemCount: kSeedStocks.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final stock = kSeedStocks[index];
                final isAdded = w.symbols.contains(stock.symbol);
                return StockPickRow(
                  key: ValueKey('pick-${stock.symbol}'),
                  stock: stock,
                  isSelected: isAdded,
                  onToggle: () => _toggle(ref, stock.symbol, isAdded),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchlistRow extends ConsumerWidget {
  const _WatchlistRow({
    required this.index,
    required this.watchlistId,
    required this.symbol,
  });

  final int index;
  final String watchlistId;
  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = stockFor(symbol);

    return Dismissible(
      key: ValueKey('dismiss-$symbol'),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.loss,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        final container = ProviderScope.containerOf(context, listen: false);
        final ctrl = container.read(watchlistControllerProvider.notifier);
        ctrl.removeSymbol(watchlistId, symbol);
        showAppSnackBar(
          context,
          message: AppStrings.removedSymbol(symbol),
          action: SnackBarAction(
            label: AppStrings.undo,
            onPressed: () => ctrl.addSymbol(watchlistId, symbol),
          ),
        );
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Icon(
                  Icons.drag_indicator_rounded,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => context.push('/ticket/$symbol'),
                  onLongPress: () => _showRemoveMenu(context, ref),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SymbolAvatar(symbol: symbol, size: 40),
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
                                stock.name,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        PriceCell(symbol: symbol, dense: true),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: AppStrings.chartAndLevels,
                icon: const Icon(Icons.candlestick_chart_rounded),
                onPressed: () => context.push('/stock/$symbol'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRemoveMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Material(
        color: context.cardBg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          child: InkWell(
            onTap: () {
              ref
                  .read(watchlistControllerProvider.notifier)
                  .removeSymbol(watchlistId, symbol);
              Navigator.pop(context);
            },
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded, color: AppColors.loss),
                  SizedBox(width: AppSpacing.md),
                  Text(
                    AppStrings.removeFromWatchlist,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
