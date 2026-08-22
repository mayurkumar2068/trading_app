import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/app_strings.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/portfolio/application/holdings_controller.dart';
import 'package:trading_app/features/portfolio/data/holdings_repository.dart';
import 'package:trading_app/features/portfolio/domain/holding.dart';
import 'package:trading_app/features/trading/domain/wallet.dart';

class _NoopHoldingsRepository implements HoldingsRepository {
  @override
  Future<List<Holding>> load() async => [];

  @override
  void save(List<Holding> holdings) {}
}

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        appBootstrapProvider.overrideWith((ref) async {
          return const BootstrapData(
            watchlists: [],
            wallet: Wallet(balance: Money(1000000 * 100)),
            holdings: [],
            orders: [],
            onboardingDone: true,
            sellTpin: AppStrings.defaultTpin,
          );
        }),
        holdingsRepositoryProvider.overrideWithValue(_NoopHoldingsRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appBootstrapProvider.future);
  });

  test(
    'buy -> buy -> partial sell -> full exit tracks avg cost by summed cost, not averaged averages',
    () {
      final controller = container.read(holdingsControllerProvider.notifier);

      // Buy 10 @ ₹100.00
      controller.applyBuy('RELIANCE', 10, const Money(10000));
      var holding = controller.holdingFor('RELIANCE')!;
      expect(holding.qty, 10);
      expect(holding.totalCost, const Money(100000));
      expect(holding.avgCost, const Money(10000));

      // Buy 5 @ ₹106.00 -> total cost 100000 + 53000 = 153000 over 15 shares
      controller.applyBuy('RELIANCE', 5, const Money(10600));
      holding = controller.holdingFor('RELIANCE')!;
      expect(holding.qty, 15);
      expect(holding.totalCost, const Money(153000));
      expect(holding.avgCost, const Money(153000 ~/ 15)); // 10200

      // Sell 6 @ ₹120.00 (proportional average-cost)
      final realised = controller.applySell('RELIANCE', 6, const Money(12000));
      holding = controller.holdingFor('RELIANCE')!;
      final expectedCostRemoved = Money((153000 * 6) ~/ 15); // 61200
      expect(holding.qty, 9);
      expect(holding.totalCost, const Money(153000) - expectedCostRemoved);
      expect(realised, const Money(12000 * 6) - expectedCostRemoved);

      // Full exit: sell the remaining 9 shares.
      controller.applySell('RELIANCE', 9, const Money(11000));
      expect(controller.holdingFor('RELIANCE'), isNull);
    },
  );

  test(
    'selling to zero removes the holding entirely, discarding any rounding residue',
    () {
      final controller = container.read(holdingsControllerProvider.notifier);

      // Cost that does not divide evenly by qty, to exercise the residue.
      controller.applyBuy('ITC', 3, const Money(10001)); // totalCost = 30003
      controller.applySell('ITC', 3, const Money(10500));

      expect(controller.holdingFor('ITC'), isNull);
      expect(container.read(holdingsControllerProvider), isEmpty);
    },
  );
}
