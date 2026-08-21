import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        padding: const EdgeInsets.all(24),
        children: [
          Text('Tick rate', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '${rate.toStringAsFixed(1)} ticks/sec/stock · '
            '${overall.toStringAsFixed(0)} ticks/sec overall',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Slider(
            value: rate,
            min: 0.5,
            max: kDefaultTicksPerSecondPerStock * 10,
            divisions: 39,
            label: rate.toStringAsFixed(1),
            onChanged: (v) => ref.read(tickRateProvider.notifier).state = v,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: kTickRatePresets.map((preset) {
              final target = kDefaultTicksPerSecondPerStock * preset;
              final selected = (rate - target).abs() < 0.01;
              return ChoiceChip(
                label: Text('${preset.toInt()}x'),
                selected: selected,
                onSelected: (_) => ref.read(tickRateProvider.notifier).state = target,
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'This screen exists to demonstrate the stress requirement: '
            'push the rate to 10x and watch Live Prices — only ticked '
            'cells repaint, and frame pacing stays smooth because the '
            'coalescer caps repaints at one per frame regardless of tick '
            'rate.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
