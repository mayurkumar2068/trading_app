import 'package:trading_app/core/failures.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/core/result.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';
import 'package:trading_app/features/trading/domain/wallet.dart';

/// Max digits allowed for a typed quantity — guards against int overflow
/// in `qty * ltp` and against a user pasting an absurd number.
const int kMaxQuantityDigits = 7;

/// Pure validation, independent of any widget. Every branch here is unit
/// tested directly; the ticket screen only wires this to text input and
/// an error label.
class OrderValidator {
  const OrderValidator();

  Result<void, AppFailure> validate({
    required OrderSide side,
    required int qty,
    required Money ltp,
    required Wallet wallet,
    required Holding? holding,
    required String symbol,
  }) {
    if (qty <= 0) {
      return const Result.failure(
        ValidationFailure('Enter a quantity greater than 0'),
      );
    }
    if (qty.toString().length > kMaxQuantityDigits) {
      return Result.failure(
        ValidationFailure(
          'Quantity can have at most $kMaxQuantityDigits digits',
        ),
      );
    }

    if (side == OrderSide.buy) {
      final orderValue = ltp * qty;
      if (orderValue > wallet.balance) {
        return Result.failure(
          InsufficientBalanceFailure(
            'Order value ${_fmt(orderValue)} exceeds available balance ${_fmt(wallet.balance)}',
          ),
        );
      }
    } else {
      final heldQty = holding?.qty ?? 0;
      if (qty > heldQty) {
        return Result.failure(
          InsufficientHoldingFailure(
            'You hold only $heldQty shares of $symbol',
          ),
        );
      }
    }

    return const Result.success(null);
  }

  String _fmt(Money m) {
    // Kept local and dependency-free (no intl import) so this file stays
    // trivially unit-testable without a formatting layer in the loop;
    // the ticket screen re-renders the same failure with AppFormatters.
    final rupees = m.paise / 100;
    return '₹${rupees.toStringAsFixed(2)}';
  }
}
