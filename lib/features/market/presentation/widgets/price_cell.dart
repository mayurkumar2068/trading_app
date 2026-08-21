import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/widgets/direction_pill.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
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

    return RepaintBoundary(
      child: FlashBox(
        tickId: quote.tickId,
        direction: quote.direction,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppFormatters.money(quote.ltp),
                // Deliberately not animated: this updates multiple times
                // a second at higher tick rates, and a counting-digit
                // animation on a value that fast reads as jittery, not
                // premium. Real trading apps (Zerodha, Robinhood,
                // Coinbase) swap the number instantly and let a colour
                // flash carry the "it moved" signal — that's FlashBox's
                // job, not this text's.
                style:
                    (dense
                            ? Theme.of(context).textTheme.bodyLarge
                            : Theme.of(context).textTheme.titleMedium)
                        ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              DirectionPill(
                change: quote.change,
                changePct: quote.changePct,
                dense: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
