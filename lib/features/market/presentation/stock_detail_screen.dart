import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/app_page_app_bar.dart';
import 'package:trading_app/app/widgets/direction_pill.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/market/domain/technicals.dart';
import 'package:trading_app/features/market/presentation/widgets/live_candle_chart.dart';

class StockDetailScreen extends ConsumerStatefulWidget {
  const StockDetailScreen({super.key, required this.symbol});

  final String symbol;

  @override
  ConsumerState<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends ConsumerState<StockDetailScreen> {
  ChartStyle _style = ChartStyle.candle;

  @override
  Widget build(BuildContext context) {
    final quote = ref.watch(quoteProvider(widget.symbol));
    final candles = ref.watch(candlesProvider(widget.symbol));
    final stock = stockFor(widget.symbol);
    final scheme = Theme.of(context).colorScheme;

    if (quote == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tech = TechnicalLevels.fromCandles(candles, quote.ltp);
    final rangePct = tech.sessionHigh.paise == tech.sessionLow.paise
        ? 0.0
        : (quote.ltp.paise - tech.sessionLow.paise) /
              (tech.sessionHigh.paise - tech.sessionLow.paise);

    return Scaffold(
      appBar: AppPageAppBar(title: stock.symbol, subtitle: stock.name),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          120,
        ),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SymbolAvatar(symbol: widget.symbol, size: 52),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        AppFormatters.money(quote.ltp),
                        key: ValueKey(quote.tickId),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DirectionPill(
                      change: quote.change,
                      changePct: quote.changePct,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Text(
                AppStrings.chartMode,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Spacer(),
              SegmentedButton<ChartStyle>(
                segments: const [
                  ButtonSegment(
                    value: ChartStyle.candle,
                    label: Text(AppStrings.candle),
                    icon: Icon(Icons.candlestick_chart_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: ChartStyle.line,
                    label: Text(AppStrings.line),
                    icon: Icon(Icons.show_chart_rounded, size: 16),
                  ),
                ],
                selected: {_style},
                onSelectionChanged: (s) => setState(() => _style = s.first),
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              child: LiveCandleChart(
                candles: candles,
                style: _style,
                height: 260,
                levels: tech,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.chartFootnote,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            AppStrings.dayRange,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppFormatters.money(tech.sessionLow),
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        AppFormatters.money(tech.sessionHigh),
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: rangePct.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.brandSoft,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.ltpInRange,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            AppStrings.technicalOverview,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.technicalOverviewBody,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  _RsiRow(rsi: tech.rsi, bias: tech.rsiBias),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(height: 1),
                  ),
                  _LevelRow(
                    label: AppStrings.resistance2,
                    value: tech.r2,
                    tone: context.lossColor,
                  ),
                  _LevelRow(
                    label: AppStrings.resistance1,
                    value: tech.r1,
                    tone: context.lossColor,
                  ),
                  _LevelRow(
                    label: AppStrings.pivot,
                    value: tech.pivot,
                    tone: scheme.primary,
                    emphasize: true,
                  ),
                  _LevelRow(
                    label: AppStrings.support1,
                    value: tech.s1,
                    tone: context.gainColor,
                  ),
                  _LevelRow(
                    label: AppStrings.support2,
                    value: tech.s2,
                    tone: context.gainColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            AppStrings.performance,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  _kv(
                    context,
                    AppStrings.open,
                    AppFormatters.money(quote.open),
                  ),
                  _kv(
                    context,
                    AppStrings.sessionHigh,
                    AppFormatters.money(tech.sessionHigh),
                  ),
                  _kv(
                    context,
                    AppStrings.sessionLow,
                    AppFormatters.money(tech.sessionLow),
                  ),
                  _kv(
                    context,
                    AppStrings.change,
                    AppFormatters.signedMoney(quote.change),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.gainColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () =>
                      context.push('/ticket/${widget.symbol}?side=buy'),
                  child: const Text(AppStrings.buy),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.lossColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () =>
                      context.push('/ticket/${widget.symbol}?side=sell'),
                  child: const Text(AppStrings.sell),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _RsiRow extends StatelessWidget {
  const _RsiRow({required this.rsi, required this.bias});

  final double rsi;
  final String bias;

  @override
  Widget build(BuildContext context) {
    final color = rsi >= 70
        ? context.lossColor
        : rsi <= 30
        ? context.gainColor
        : Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.rsi14,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                bias,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Text(
          rsi.toStringAsFixed(1),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.label,
    required this.value,
    required this.tone,
    this.emphasize = false,
  });

  final String label;
  final Money value;
  final Color tone;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
                color: emphasize
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            AppFormatters.money(value),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: tone,
              fontSize: emphasize ? 15 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
