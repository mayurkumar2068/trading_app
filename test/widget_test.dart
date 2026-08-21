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
    // Pump past the bootstrap future, the first frame, and the row
    // list's staggered entrance animation (up to ~35ms * 9 rows + a
    // 380ms fade/slide) so no Future.delayed timers are left pending
    // when the test ends.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Live Prices'), findsOneWidget);
    expect(find.text('RELIA'), findsOneWidget);
  });
}
