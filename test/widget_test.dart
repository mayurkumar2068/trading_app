import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/data/store/schema.dart';

void main() {
  testWidgets('app boots to the explore dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.onboardingDone: '1',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const TradingApp(),
      ),
    );
    await tester.pump();
    // Past splash min-visible, then past staggered FadeSlideIn delays.
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text(AppStrings.tabExplore), findsWidgets);
    expect(find.text(AppStrings.allStocks), findsOneWidget);
    expect(find.text('RELIANCE'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
