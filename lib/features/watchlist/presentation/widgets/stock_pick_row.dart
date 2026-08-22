import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/live_candle_chart.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';

/// Explore-style stock row with a checkbox — shared by watchlist detail
/// and the searchable picker sheet.
class StockPickRow extends ConsumerWidget {
  const StockPickRow({
    super.key,
    required this.stock,
    required this.isSelected,
    required this.onToggle,
    this.showMiniChart = true,
  });

  final SeedStock stock;
  final bool isSelected;
  final VoidCallback onToggle;
  final bool showMiniChart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candles = ref.watch(candlesProvider(stock.symbol));

    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.45)
                  : context.borderColor,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle(),
              ),
              SymbolAvatar(symbol: stock.symbol, size: 40),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      stock.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (showMiniChart) ...[
                SizedBox(
                  width: 64,
                  height: 36,
                  child: LiveCandleChart(
                    candles: candles.length > 16
                        ? candles.sublist(candles.length - 16)
                        : candles,
                    style: ChartStyle.line,
                    height: 36,
                    showLevelLabels: false,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              PriceCell(symbol: stock.symbol, dense: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filters [kSeedStocks] by symbol or company name (case-insensitive).
List<SeedStock> filterSeedStocks(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return kSeedStocks;
  return kSeedStocks
      .where(
        (s) =>
            s.symbol.toLowerCase().contains(q) ||
            s.name.toLowerCase().contains(q),
      )
      .toList();
}
