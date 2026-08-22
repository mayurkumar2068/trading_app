import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/widgets/direction_pill.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/flash_box.dart';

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
