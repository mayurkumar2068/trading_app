import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
    for (final w in watchlists) {
      if (w.id == watchlistId) {
        watchlist = w;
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
            icon: const Icon(Icons.add),
            onPressed: () => SymbolPickerSheet.show(
              context,
              watchlistId: w.id,
              alreadyAdded: w.symbols,
            ),
          ),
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
              itemCount: w.symbols.length,
              onReorder: (oldIndex, newIndex) {
                ref.read(watchlistControllerProvider.notifier).reorderSymbols(
                      w.id,
                      oldIndex,
                      newIndex,
                    );
              },
              itemBuilder: (context, index) {
                final symbol = w.symbols[index];
                return _WatchlistRow(
                  key: ValueKey(symbol),
                  index: index,
                  watchlistId: w.id,
                  symbol: symbol,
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
    super.key,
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
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(watchlistControllerProvider.notifier).removeSymbol(watchlistId, symbol);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed $symbol'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => ref.read(watchlistControllerProvider.notifier).addSymbol(watchlistId, symbol),
            ),
          ),
        );
      },
      child: ListTile(
        onTap: () => context.push('/ticket/$symbol'),
        onLongPress: () => _showRemoveMenu(context, ref),
        leading: ReorderableDragStartListener(
          index: index,
          child: const Icon(Icons.drag_handle),
        ),
        title: Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(stock.name, overflow: TextOverflow.ellipsis),
        trailing: PriceCell(symbol: symbol, dense: true),
      ),
    );
  }

  void _showRemoveMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete_outline),
          title: const Text('Remove from watchlist'),
          onTap: () {
            ref.read(watchlistControllerProvider.notifier).removeSymbol(watchlistId, symbol);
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
            const Icon(Icons.playlist_add, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('This watchlist is empty', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text('Add stocks to start tracking their price.', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add stocks')),
          ],
        ),
      ),
    );
  }
}
