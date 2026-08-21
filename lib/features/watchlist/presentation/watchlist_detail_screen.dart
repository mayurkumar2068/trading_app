import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/empty_icon.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/watchlist/application/watchlist_controller.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';
import 'package:trading_app/features/watchlist/presentation/symbol_picker_sheet.dart';

class WatchlistDetailScreen extends ConsumerWidget {
  const WatchlistDetailScreen({super.key, required this.watchlistId});

  final String watchlistId;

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
      return const Scaffold(body: Center(child: Text('Watchlist not found')));
    }
    final w = watchlist;

    return Scaffold(
      appBar: AppBar(
        title: Text(w.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => SymbolPickerSheet.show(
              context,
              watchlistId: w.id,
              alreadyAdded: w.symbols,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: w.symbols.isEmpty
          ? _EmptyWatchlist(
              onAdd: () => SymbolPickerSheet.show(
                context,
                watchlistId: w.id,
                alreadyAdded: w.symbols,
              ),
            )
          : ReorderableListView.builder(
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxxl,
              ),
              itemCount: w.symbols.length,
              onReorder: (oldIndex, newIndex) {
                ref
                    .read(watchlistControllerProvider.notifier)
                    .reorderSymbols(w.id, oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final symbol = w.symbols[index];
                return Padding(
                  key: ValueKey(symbol),
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _WatchlistRow(
                    index: index,
                    watchlistId: w.id,
                    symbol: symbol,
                  ),
                );
              },
            ),
    );
  }
}

/// Keyed by symbol, and resolves its own quote by symbol — never by
/// index — inside [PriceCell]. This is the whole mechanism behind
/// "reorder can't mis-bind a price": the row never receives a price as a
/// parameter and never knows its position in the list.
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
        ref
            .read(watchlistControllerProvider.notifier)
            .removeSymbol(watchlistId, symbol);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            content: Text('Removed $symbol'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => ref
                  .read(watchlistControllerProvider.notifier)
                  .addSymbol(watchlistId, symbol),
            ),
          ),
        );
      },
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.push('/ticket/$symbol'),
          onLongPress: () => _showRemoveMenu(context, ref),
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
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    );
  }

  void _showRemoveMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete_outline_rounded),
          title: const Text('Remove from watchlist'),
          onTap: () {
            ref
                .read(watchlistControllerProvider.notifier)
                .removeSymbol(watchlistId, symbol);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}

class _EmptyWatchlist extends StatelessWidget {
  const _EmptyWatchlist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyIcon(icon: Icons.playlist_add_rounded),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'This watchlist is empty',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Add stocks to start tracking their price.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add stocks'),
            ),
          ],
        ),
      ),
    );
  }
}
