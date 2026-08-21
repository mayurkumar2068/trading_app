import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/features/trading/domain/order.dart';

final ordersControllerProvider =
    NotifierProvider<OrdersController, List<Order>>(OrdersController.new);

/// Append-only order log. Kept in memory (seeded from bootstrap) rather
/// than round-tripped through disk on every append — appending straight
/// to persisted state would race the debounced writer's own in-flight
/// write on rapid successive orders.
class OrdersController extends Notifier<List<Order>> {
  @override
  List<Order> build() => ref.watch(appBootstrapProvider).requireValue.orders;

  void append(Order order) {
    state = [...state, order];
    ref.read(orderRepositoryProvider).save(state);
  }
}
