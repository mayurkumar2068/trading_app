import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/features/market/application/market_providers.dart';

/// Hidden debug screen for driving the stress requirement: a slider that
/// sets `ticksPerSecondPerStock` live, plus 1x/5x/10x presets (10x = 100
/// ticks/sec overall — comfortably past the brief's stress bar). Being
/// able to crank this live is the single best thing to show on camera.
class DebugSettingsScreen extends ConsumerWidget {
  const DebugSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(tickRateProvider);
    final overall = rate * kSeedStocks.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Debug Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.brand.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.speed_rounded,
                          color: AppColors.brand,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tick rate',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${rate.toStringAsFixed(1)}/sec/stock · ${overall.toStringAsFixed(0)}/sec overall',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: rate,
                    min: 0.5,
                    max: kDefaultTicksPerSecondPerStock * 10,
                    divisions: 39,
                    label: rate.toStringAsFixed(1),
                    onChanged: (v) =>
                        ref.read(tickRateProvider.notifier).state = v,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: kTickRatePresets.map((preset) {
                      final target = kDefaultTicksPerSecondPerStock * preset;
                      final selected = (rate - target).abs() < 0.01;
                      return ChoiceChip(
                        label: Text('${preset.toInt()}x'),
                        selected: selected,
                        onSelected: (_) =>
                            ref.read(tickRateProvider.notifier).state = target,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Push the rate to 10x and watch Live Prices — only ticked cells '
                    'repaint, and frame pacing stays smooth because the coalescer '
                    'caps repaints at one per frame regardless of tick rate.',
                    style: Theme.of(context).textTheme.bodySmall,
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
