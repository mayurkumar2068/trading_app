import 'package:intl/intl.dart';

import 'money.dart';

/// en_IN currency, percentage and signed-change formatting.
///
/// Grouping is lakh-style (₹1,23,456.78), not western (₹123,456.78) —
/// correct for the domain, and a detail that's easy to get wrong.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _currencyWhole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String money(Money m) => _currency.format(m.rupees);

  static String moneyWhole(Money m) => _currencyWhole.format(m.rupees);

  /// Signed currency, e.g. "+₹120.50" / "-₹45.00".
  static String signedMoney(Money m) {
    final formatted = _currency.format(m.abs().rupees);
    if (m.isNegative) return '-$formatted';
    if (m.isPositive) return '+$formatted';
    return formatted;
  }

  static String percent(double pct, {int decimals = 2}) {
    final sign = pct > 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(decimals)}%';
  }

  static String quantity(int qty) =>
      NumberFormat.decimalPattern('en_IN').format(qty);

  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');

  static String dateTime(DateTime dt) => _dateTime.format(dt);

  /// Short receipt id, e.g. `#A3F2B91C`.
  static String orderRef(String id) =>
      '#${id.replaceAll('-', '').substring(0, 8).toUpperCase()}';
}
