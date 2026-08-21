import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/trading/domain/fill.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';

/// Shows the actual fill price, which may differ by a tick from what was
/// on screen when the button was pressed — that's correct market
/// behaviour, not a bug, and is shown rather than hidden.
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.fill});

  final Fill fill;

  @override
  Widget build(BuildContext context) {
    final color = fill.side == OrderSide.buy ? AppColors.gain : AppColors.loss;

    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmed'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: color, size: 72),
            const SizedBox(height: 16),
            Text(
              '${fill.side.label} order filled',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            _Row('Symbol', fill.symbol),
            _Row('Side', fill.side.label),
            _Row('Quantity', '${fill.qty}'),
            _Row('Fill price', AppFormatters.money(fill.priceAtFill)),
            _Row('Total value', AppFormatters.money(fill.value)),
            _Row('New balance', AppFormatters.money(fill.newBalance)),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/prices'),
                    child: const Text('Done'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.go('/holdings'),
                    child: const Text('View holdings'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
