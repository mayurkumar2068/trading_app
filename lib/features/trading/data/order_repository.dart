import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trading_app/data/store/debounced_writer.dart';
import 'package:trading_app/data/store/key_value_store.dart';
import 'package:trading_app/data/store/schema.dart';
import 'package:trading_app/features/trading/domain/order.dart';

abstract class OrderRepository {
  Future<List<Order>> load();
  void save(List<Order> orders);
}

class PrefsOrderRepository implements OrderRepository {
  PrefsOrderRepository(this._store, this._writer);

  final KeyValueStore _store;
  final DebouncedWriter _writer;

  @override
  Future<List<Order>> load() async {
    final raw = await _store.read(StorageKeys.orders);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      debugPrint('OrderRepository: failed to parse orders ($e)\n$st');
      return [];
    }
  }

  @override
  void save(List<Order> orders) {
    _writer.write(
      StorageKeys.orders,
      jsonEncode(orders.map((o) => o.toJson()).toList()),
    );
  }
}
