import 'package:trading_app/core/app_strings.dart';

enum OrderSide {
  buy,
  sell;

  String get label => this == OrderSide.buy ? AppStrings.buy : AppStrings.sell;

  static OrderSide fromJson(String value) => OrderSide.values.byName(value);
}
