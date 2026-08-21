import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/portfolio/application/sort_providers.dart';

/// Total invested, current value, total P&L — all derived from the same
/// snapshot the rows render, so this provably equals the sum of visible
/// rows every frame.
class SummaryHeader extends ConsumerWidget {
  const SummaryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (invested, current) = ref.watch(portfolioTotalsProvider);
    final pnl = current - invested;
    final pnlPct = invested.isZero ? 0.0 : pnl.paise / invested.paise * 100;
    final color = pnl.isNegative ? AppColors.loss : (pnl.isPositive ? AppColors.gain : AppColors.flat);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: _Stat(label: 'Invested', value: AppFormatters.money(invested))),
            Expanded(child: _Stat(label: 'Current value', value: AppFormatters.money(current))),
            Expanded(
              child: _Stat(
                label: 'Total P&L',
                value: '${AppFormatters.signedMoney(pnl)}\n(${AppFormatters.percent(pnlPct)})',
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color)),
      ],
    );
  }
}
