import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_header_icon_button.dart';
import 'package:trading_app/app/widgets/app_page_app_bar.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/profile/presentation/profile_sheet.dart';

/// Live market tape. Each quote cell listens to one symbol only, so a tick
/// does not rebuild the complete list or unrelated rows.
class LivePricesScreen extends ConsumerWidget {
  const LivePricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickRate = ref.watch(tickRateProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppPageAppBar(
        title: 'Market',
        actions: [
          AppHeaderIconButton(
            icon: Icons.tune_rounded,
            tooltip: 'Market feed settings',
            onPressed: () => context.push('/debug-settings'),
          ),
          const ProfileAvatarButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00A86B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MARKET WATCH',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Simulated NSE market · Live price feed',
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${tickRate.toStringAsFixed(tickRate % 1 == 0 ? 0 : 1)} ticks/s',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  'NSE · EQUITY',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
                const Spacer(),
                Text(
                  'LTP',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 66),
                Text(
                  'CHANGE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: kSeedStocks.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final stock = kSeedStocks[index];
                return _MarketQuoteRow(
                  key: ValueKey(stock.symbol),
                  symbol: stock.symbol,
                  companyName: stock.name,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 13,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Prices are simulated for this assignment and are not exchange quotes.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketQuoteRow extends StatelessWidget {
  const _MarketQuoteRow({
    super.key,
    required this.symbol,
    required this.companyName,
  });

  final String symbol;
  final String companyName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/ticket/$symbol'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: PriceCell(symbol: symbol, dense: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
