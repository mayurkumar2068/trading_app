import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/domain/quote.dart';
import 'package:trading_app/features/market/presentation/widgets/flash_box.dart';

/// LTP + change/change%, live, for one [symbol].
///
/// This is the cell-level `ConsumerWidget` boundary the plan calls for:
/// it watches `quoteProvider(symbol)` (a `.select` over the shared
/// snapshot) directly, so it — and only it — rebuilds when this symbol's
/// quote changes. The parent row/list is never rebuilt for a price tick.
///
/// Wrapped in its own [RepaintBoundary] so a flashing cell can't dirty
/// its neighbours' compositor layers.
class PriceCell extends ConsumerWidget {
  const PriceCell({super.key, required this.symbol, this.dense = false});

  final String symbol;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    if (quote == null) return const SizedBox.shrink();

    final color = switch (quote.direction) {
      Direction.up => AppColors.gain,
      Direction.down => AppColors.loss,
      Direction.flat => AppColors.flat,
    };
    final arrow = switch (quote.direction) {
      Direction.up => '▲',
      Direction.down => '▼',
      Direction.flat => '',
    };

    return RepaintBoundary(
      child: FlashBox(
        tickId: quote.tickId,
        direction: quote.direction,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppFormatters.money(quote.ltp),
                style: dense
                    ? Theme.of(context).textTheme.bodyLarge
                    : Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '$arrow ${AppFormatters.signedMoney(quote.change)} (${AppFormatters.percent(quote.changePct)})',
                style: TextStyle(color: color, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
