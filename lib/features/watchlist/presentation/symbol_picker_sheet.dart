import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/watchlist/application/watchlist_controller.dart';

/// Bottom sheet listing all 10 stocks; already-added ones are disabled
/// with a hint rather than hidden, so the full universe stays visible.
class SymbolPickerSheet extends ConsumerWidget {
  const SymbolPickerSheet({
    super.key,
    required this.watchlistId,
    required this.alreadyAdded,
  });

  final String watchlistId;
  final List<String> alreadyAdded;

  static Future<void> show(
    BuildContext context, {
    required String watchlistId,
    required List<String> alreadyAdded,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => SymbolPickerSheet(
        watchlistId: watchlistId,
        alreadyAdded: alreadyAdded,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: AppSpacing.md),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Add stocks',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                itemCount: kSeedStocks.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final stock = kSeedStocks[index];
                  final added = alreadyAdded.contains(stock.symbol);
                  return Opacity(
                    opacity: added ? 0.45 : 1,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      leading: SymbolAvatar(symbol: stock.symbol, size: 40),
                      title: Text(
                        stock.symbol,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(stock.name),
                      trailing: added
                          ? const Text(
                              'Added',
                              style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : const Icon(Icons.add_circle_outline_rounded),
                      enabled: !added,
                      onTap: added
                          ? null
                          : () {
                              ref
                                  .read(watchlistControllerProvider.notifier)
                                  .addSymbol(watchlistId, stock.symbol);
                              Navigator.pop(context);
                            },
                    ),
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
