import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/failures.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';
import 'package:trading_app/features/trading/domain/order_side.dart';
import 'package:trading_app/features/trading/domain/order_validator.dart';
import 'package:trading_app/features/trading/domain/wallet.dart';

void main() {
  const validator = OrderValidator();
  const wallet = Wallet(balance: Money(1000000 * 100)); // ₹10,00,000
  const ltp = Money(28505); // ₹285.05

  group('OrderValidator', () {
    test('zero quantity is blocked', () {
      final result = validator.validate(
        side: OrderSide.buy,
        qty: 0,
        ltp: ltp,
        wallet: wallet,
        holding: null,
        symbol: 'RELIANCE',
      );
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('negative quantity is blocked', () {
      final result = validator.validate(
        side: OrderSide.buy,
        qty: -5,
        ltp: ltp,
        wallet: wallet,
        holding: null,
        symbol: 'RELIANCE',
      );
      expect(result.isFailure, isTrue);
    });

    test('quantity over the digit cap is blocked', () {
      final result = validator.validate(
        side: OrderSide.buy,
        qty: 100000000, // 9 digits
        ltp: ltp,
        wallet: wallet,
        holding: null,
        symbol: 'RELIANCE',
      );
      expect(result.isFailure, isTrue);
    });

    test('buy exceeding balance is blocked with the correct message', () {
      final result = validator.validate(
        side: OrderSide.buy,
        qty: 1000000, // qty * ltp vastly exceeds balance
        ltp: ltp,
        wallet: wallet,
        holding: null,
        symbol: 'RELIANCE',
      );
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<InsufficientBalanceFailure>());
    });

    test('buy within balance succeeds', () {
      final result = validator.validate(
        side: OrderSide.buy,
        qty: 10,
        ltp: ltp,
        wallet: wallet,
        holding: null,
        symbol: 'RELIANCE',
      );
      expect(result.isSuccess, isTrue);
    });

    test('sell exceeding held quantity is blocked', () {
      const holding = Holding(
        symbol: 'RELIANCE',
        qty: 5,
        totalCost: Money(142525),
      );
      final result = validator.validate(
        side: OrderSide.sell,
        qty: 6,
        ltp: ltp,
        wallet: wallet,
        holding: holding,
        symbol: 'RELIANCE',
      );
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<InsufficientHoldingFailure>());
      expect(result.failureOrNull!.message, contains('5 shares'));
    });

    test('sell with no holding at all is blocked at N = 0', () {
      final result = validator.validate(
        side: OrderSide.sell,
        qty: 1,
        ltp: ltp,
        wallet: wallet,
        holding: null,
        symbol: 'RELIANCE',
      );
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull!.message, contains('0 shares'));
    });

    test('sell within held quantity succeeds', () {
      const holding = Holding(
        symbol: 'RELIANCE',
        qty: 10,
        totalCost: Money(285050),
      );
      final result = validator.validate(
        side: OrderSide.sell,
        qty: 10,
        ltp: ltp,
        wallet: wallet,
        holding: holding,
        symbol: 'RELIANCE',
      );
      expect(result.isSuccess, isTrue);
    });
  });
}
