import 'package:flutter/material.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';

class StockPickRow extends StatelessWidget {
  const StockPickRow({
    super.key,
    required this.stock,
    required this.isSelected,
    required this.onToggle,
  });

  final SeedStock stock;
  final bool isSelected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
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
                  ? Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.45)
                  : context.borderColor,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Checkbox(value: isSelected, onChanged: (_) => onToggle()),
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
              const SizedBox(width: AppSpacing.sm),
              PriceCell(symbol: stock.symbol, dense: true),
            ],
          ),
        ),
      ),
    );
  }
}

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
