import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/motion.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_page_app_bar.dart';
import 'package:trading_app/app/widgets/fade_slide_in.dart';
import 'package:trading_app/app/widgets/pressable_scale.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/profile/presentation/profile_sheet.dart';

/// The stress-test screen: 10 rows, each subscribed to exactly one
/// symbol's quote. At 10x tick rate this is 100 ticks/sec flowing
/// through a single coalesced repaint per frame.
class LivePricesScreen extends ConsumerWidget {
  const LivePricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppPageAppBar(
        title: AppStrings.livePrices,
        actions: const [ProfileAvatarButton()],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        itemCount: kSeedStocks.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => FadeSlideIn(
          key: ValueKey(kSeedStocks[index].symbol),
          delay: AppMotion.staggerStep * index,
          child: _LiveRow(stock: kSeedStocks[index]),
        ),
      ),
    );
  }
}

/// A plain (non-reactive) row: symbol/name are static once built, so this
/// widget never rebuilds on a price tick — only the [PriceCell] inside it
/// does.
class _LiveRow extends StatelessWidget {
  const _LiveRow({required this.stock});

  final SeedStock stock;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: () => context.push('/ticket/${stock.symbol}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              SymbolAvatar(symbol: stock.symbol),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      stock.symbol,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stock.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PriceCell(symbol: stock.symbol),
              IconButton(
                tooltip: AppStrings.chart,
                icon: const Icon(Icons.candlestick_chart_rounded),
                onPressed: () => context.push('/stock/${stock.symbol}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
