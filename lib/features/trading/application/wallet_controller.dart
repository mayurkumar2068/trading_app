import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/money.dart';
import 'package:trading_app/features/trading/domain/wallet.dart';

final walletControllerProvider = NotifierProvider<WalletController, Wallet>(
  WalletController.new,
);

class WalletController extends Notifier<Wallet> {
  @override
  Wallet build() => ref.watch(appBootstrapProvider).requireValue.wallet;

  void _commit(Wallet next) {
    state = next;
    ref.read(walletRepositoryProvider).save(next);
  }

  void debit(Money amount) =>
      _commit(state.copyWith(balance: state.balance - amount));

  void credit(Money amount) =>
      _commit(state.copyWith(balance: state.balance + amount));
}
