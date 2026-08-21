import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';

/// The stress-test screen: 10 rows, each subscribed to exactly one
/// symbol's quote. At 10x tick rate this is 100 ticks/sec flowing
/// through a single coalesced repaint per frame.
class LivePricesScreen extends ConsumerWidget {
  const LivePricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Prices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Debug settings',
            onPressed: () => context.push('/debug-settings'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: kSeedStocks.length,
        itemExtent: 76,
        itemBuilder: (context, index) => _LiveRow(stock: kSeedStocks[index]),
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
    return InkWell(
      onTap: () => context.push('/ticket/${stock.symbol}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(stock.symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    stock.name,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            PriceCell(symbol: stock.symbol),
          ],
        ),
      ),
    );
  }
}
