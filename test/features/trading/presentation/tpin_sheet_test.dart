import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/trading/application/tpin_controller.dart';

void main() {
  group('isTpinValid', () {
    test('accepts matching PIN', () {
      expect(isTpinValid('2468', '2468'), isTrue);
    });

    test('rejects wrong PIN', () {
      expect(isTpinValid('1234', '2468'), isFalse);
    });

    test('rejects partial PIN', () {
      expect(isTpinValid('246', '2468'), isFalse);
    });

    test('accepts trimmed PIN', () {
      expect(isTpinValid(' 2468 ', '2468'), isTrue);
    });
  });

  group('tpinFormatValid', () {
    test('accepts 4 digits', () {
      expect(tpinFormatValid('1357'), isTrue);
    });

    test('rejects letters', () {
      expect(tpinFormatValid('24ab'), isFalse);
    });
  });
}
