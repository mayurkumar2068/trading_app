import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/motion.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_header_icon_button.dart';
import 'package:trading_app/app/widgets/app_page_app_bar.dart';
import 'package:trading_app/app/widgets/direction_pill.dart';
import 'package:trading_app/app/widgets/empty_icon.dart';
import 'package:trading_app/app/widgets/fade_slide_in.dart';
import 'package:trading_app/app/widgets/pressable_scale.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/presentation/widgets/flash_box.dart';
import 'package:trading_app/features/portfolio/application/sort_providers.dart';
import 'package:trading_app/features/portfolio/presentation/summary_header.dart';
import 'package:trading_app/features/profile/presentation/profile_sheet.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = ref.watch(sortedHoldingSymbolsProvider);

    return Scaffold(
      appBar: AppRootAppBar(
        title: AppStrings.holdingsTitle,
        actions: const [_SortMenu(), ProfileAvatarButton()],
      ),
      body: symbols.isEmpty
          ? _EmptyHoldings(onBrowse: () => context.go('/home'))
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
              children: [
                const SummaryHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Text(
                        AppStrings.holdingCount(symbols.length),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      for (final (index, symbol) in symbols.indexed) ...[
                        FadeSlideIn(
                          key: ValueKey(symbol),
                          delay: AppMotion.staggerStep * index,
                          child: _HoldingRow(symbol: symbol),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(holdingSortKeyProvider);
    return PopupMenuButton<HoldingSortKey>(
      tooltip: AppStrings.sort,
      offset: const Offset(0, 52),
      initialValue: current,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      onSelected: (key) =>
          ref.read(holdingSortKeyProvider.notifier).state = key,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: HoldingSortKey.pnl,
          child: Text(AppStrings.sortByPnl),
        ),
        PopupMenuItem(
          value: HoldingSortKey.symbol,
          child: Text(AppStrings.sortBySymbol),
        ),
        PopupMenuItem(
          value: HoldingSortKey.currentValue,
          child: Text(AppStrings.sortByValue),
        ),
      ],
      child: const AppHeaderIconButton(
        icon: Icons.swap_vert_rounded,
        tooltip: AppStrings.sort,
      ),
    );
  }
}

class _HoldingRow extends ConsumerWidget {
  const _HoldingRow({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(holdingViewProvider(symbol));
    if (view == null) return const SizedBox.shrink();

    return RepaintBoundary(
      child: PressableScale(
        onTap: () => context.push('/ticket/$symbol?side=sell'),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SymbolAvatar(symbol: symbol),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        symbol,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.sharesAvg(
                          view.holding.qty,
                          AppFormatters.money(view.holding.avgCost),
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (view.quote != null)
                      FlashBox(
                        tickId: view.quote!.tickId,
                        direction: view.quote!.direction,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            AppStrings.ltp(
                              AppFormatters.money(view.quote!.ltp),
                            ),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      AppFormatters.money(view.currentValue),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    DirectionPill(
                      change: view.pnl,
                      changePct: view.pnlPct,
                      dense: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHoldings extends StatelessWidget {
  const _EmptyHoldings({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyIcon(icon: Icons.pie_chart_rounded),
            const SizedBox(height: AppSpacing.xl),
            Text(
              AppStrings.noHoldingsYet,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.noHoldingsBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton.icon(
              onPressed: onBrowse,
              icon: const Icon(Icons.trending_up_rounded),
              label: const Text(AppStrings.browseLivePrices),
            ),
          ],
        ),
      ),
    );
  }
}
