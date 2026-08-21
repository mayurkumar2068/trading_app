import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money.dart';

void main() {
  group('Money', () {
    test('addition and subtraction are exact', () {
      const a = Money(10050);
      const b = Money(2599);
      expect((a + b).paise, 12649);
      expect((a - b).paise, 7451);
    });

    test('multiplication by an int quantity is exact', () {
      const price = Money(28505); // ₹285.05
      expect((price * 3).paise, 85515);
    });

    test('comparisons', () {
      expect(const Money(100) < const Money(200), isTrue);
      expect(const Money(200) > const Money(100), isTrue);
      expect(const Money(100) <= const Money(100), isTrue);
      expect(Money.zero, const Money(0));
    });

    test('isNegative / isPositive / isZero', () {
      expect(const Money(-1).isNegative, isTrue);
      expect(const Money(1).isPositive, isTrue);
      expect(const Money(0).isZero, isTrue);
    });

    test(
      '1000-op random fuzz never drifts from an independently-tracked total',
      () {
        // Simulates 1000 buys/sells against a running total kept two ways:
        // via Money arithmetic, and via plain int arithmetic. If Money ever
        // introduced float drift, these would diverge.
        final random = Random(42);
        var moneyTotal = Money.zero;
        var intTotal = 0;

        for (var i = 0; i < 1000; i++) {
          final priceRupees = 1 + random.nextInt(5000);
          final pricePaise = priceRupees * 100 + random.nextInt(100);
          final qty = 1 + random.nextInt(50);
          final sign = random.nextBool() ? 1 : -1;

          final delta = Money(pricePaise * qty * sign);
          moneyTotal += delta;
          intTotal += pricePaise * qty * sign;
        }

        expect(moneyTotal.paise, intTotal);
      },
    );
  });
}
