import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/watchlist/application/watchlist_controller.dart';

/// Bottom sheet listing all 10 stocks; already-added ones are disabled
/// with a hint rather than hidden, so the full universe stays visible.
class SymbolPickerSheet extends ConsumerWidget {
  const SymbolPickerSheet({super.key, required this.watchlistId, required this.alreadyAdded});

  final String watchlistId;
  final List<String> alreadyAdded;

  static Future<void> show(BuildContext context, {required String watchlistId, required List<String> alreadyAdded}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SymbolPickerSheet(watchlistId: watchlistId, alreadyAdded: alreadyAdded),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            )),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Add stocks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: kSeedStocks.length,
                itemBuilder: (context, index) {
                  final stock = kSeedStocks[index];
                  final added = alreadyAdded.contains(stock.symbol);
                  return ListTile(
                    title: Text(stock.symbol),
                    subtitle: Text(stock.name),
                    trailing: added ? const Text('Added', style: TextStyle(color: Colors.grey)) : null,
                    enabled: !added,
                    onTap: added
                        ? null
                        : () {
                            ref.read(watchlistControllerProvider.notifier).addSymbol(watchlistId, stock.symbol);
                            Navigator.pop(context);
                          },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
