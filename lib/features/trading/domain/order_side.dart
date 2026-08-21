enum OrderSide {
  buy,
  sell;

  String get label => this == OrderSide.buy ? 'Buy' : 'Sell';

  static OrderSide fromJson(String value) => OrderSide.values.byName(value);
}
