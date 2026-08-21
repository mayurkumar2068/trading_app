import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/bootstrap.dart';

void main() {
  testWidgets('app boots to the live prices screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const TradingApp(),
      ),
    );
    // Not pumpAndSettle: the market feed's periodic timer keeps
    // scheduling frames forever by design, so "settle" never happens.
    // A couple of pumps is enough to flush the bootstrap future and the
    // first frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Live Prices'), findsOneWidget);
    expect(find.text('RELIA'), findsOneWidget);
  });
}
