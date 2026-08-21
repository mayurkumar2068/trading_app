import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/app/theme.dart';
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
  const TicketScreen({super.key, required this.symbol, required this.initialSide});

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
    final holding = ref.watch(holdingsControllerProvider.select(
      (holdings) {
        for (final h in holdings) {
          if (h.symbol == widget.symbol) return h;
        }
        return null;
      },
    ));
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
    final errorText = _qtyController.text.isEmpty ? null : validation.failureOrNull?.message;
    final canSubmit = _qtyController.text.isNotEmpty && validation.isSuccess;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.symbol} · ${stock.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('LTP', style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  AppFormatters.money(quote.ltp),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SegmentedButton<OrderSide>(
              segments: const [
                ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
                ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
              ],
              selected: {_side},
              onSelectionChanged: (selection) => setState(() => _side = selection.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(kMaxQuantityDigits),
              ],
              decoration: InputDecoration(
                labelText: 'Quantity',
                errorText: errorText,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Order value'),
                Text(AppFormatters.money(orderValue), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_side == OrderSide.buy ? 'Available balance' : 'Shares held'),
                Text(
                  _side == OrderSide.buy
                      ? AppFormatters.money(wallet.balance)
                      : '${holding?.qty ?? 0}',
                ),
              ],
            ),
            const Spacer(),
            FilledButton(
              onPressed: canSubmit ? () => _submit(context) : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: _side == OrderSide.buy ? AppColors.gain : AppColors.loss,
              ),
              child: Text('${_side.label} ${widget.symbol}'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final result = ref.read(tradeControllerProvider).submit(
          symbol: widget.symbol,
          side: _side,
          qty: _qty,
        );
    result.fold(
      (fill) => context.pushReplacement('/confirmation', extra: fill),
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
    );
  }
}
