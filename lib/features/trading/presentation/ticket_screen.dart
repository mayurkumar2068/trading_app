import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
import 'package:trading_app/app/widgets/direction_pill.dart';
import 'package:trading_app/app/widgets/symbol_avatar.dart';
import 'package:trading_app/core/constants.dart';
import 'package:trading_app/core/formatters.dart';
import 'package:trading_app/features/market/application/market_providers.dart';
import 'package:trading_app/features/portfolio/application/holdings_controller.dart';
import 'package:trading_app/features/trading/application/trade_controller.dart';
import 'package:trading_app/features/trading/application/wallet_controller.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';
import 'package:trading_app/features/trading/domain/order_validator.dart';

/// `/ticket/:symbol?side=buy` — deep-linkable, pre-fillable from a
/// watchlist row (side defaults to buy) or a holdings row (side=sell).
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({
    super.key,
    required this.symbol,
    required this.initialSide,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  late OrderSide _side = widget.initialSide;
  final _qtyController = TextEditingController();
  static const _validator = OrderValidator();

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int get _qty => int.tryParse(_qtyController.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final quote = ref.watch(quoteProvider(widget.symbol));
    final wallet = ref.watch(walletControllerProvider);
    final holding = ref.watch(
      holdingsControllerProvider.select((holdings) {
        for (final h in holdings) {
          if (h.symbol == widget.symbol) return h;
        }
        return null;
      }),
    );
    final stock = stockFor(widget.symbol);

    if (quote == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final orderValue = quote.ltp * _qty;
    final validation = _validator.validate(
      side: _side,
      qty: _qty,
      ltp: quote.ltp,
      wallet: wallet,
      holding: holding,
      symbol: widget.symbol,
    );
    final errorText = _qtyController.text.isEmpty
        ? null
        : validation.failureOrNull?.message;
    final canSubmit = _qtyController.text.isNotEmpty && validation.isSuccess;
    final sideColor = _side == OrderSide.buy
        ? context.gainColor
        : context.lossColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Trade')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    SymbolAvatar(symbol: widget.symbol, size: 48),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.symbol,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            stock.name,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormatters.money(quote.ltp),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        DirectionPill(
                          change: quote.change,
                          changePct: quote.changePct,
                          dense: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SegmentedButton<OrderSide>(
              segments: const [
                ButtonSegment(
                  value: OrderSide.buy,
                  label: Text('Buy'),
                  icon: Icon(Icons.add_rounded),
                ),
                ButtonSegment(
                  value: OrderSide.sell,
                  label: Text('Sell'),
                  icon: Icon(Icons.remove_rounded),
                ),
              ],
              selected: {_side},
              onSelectionChanged: (selection) =>
                  setState(() => _side = selection.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: sideColor.withValues(alpha: 0.14),
                selectedForegroundColor: sideColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              style: Theme.of(context).textTheme.titleMedium,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(kMaxQuantityDigits),
              ],
              decoration: InputDecoration(
                labelText: 'Quantity',
                errorText: errorText,
                errorMaxLines: 2,
                prefixIcon: const Icon(Icons.tag_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Order value',
                      value: AppFormatters.money(orderValue),
                      emphasize: true,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Divider(height: 1),
                    ),
                    _SummaryRow(
                      label: _side == OrderSide.buy
                          ? 'Available balance'
                          : 'Shares held',
                      value: _side == OrderSide.buy
                          ? AppFormatters.money(wallet.balance)
                          : '${holding?.qty ?? 0}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FilledButton(
              onPressed: canSubmit ? () => _submit(context) : null,
              style: FilledButton.styleFrom(
                backgroundColor: sideColor,
                disabledBackgroundColor: null,
              ),
              child: Text('${_side.label} ${widget.symbol}'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final result = ref
        .read(tradeControllerProvider)
        .submit(symbol: widget.symbol, side: _side, qty: _qty);
    result.fold(
      (fill) => context.pushReplacement('/confirmation', extra: fill),
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          content: Text(failure.message),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: emphasize
              ? Theme.of(context).textTheme.titleMedium
              : Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
