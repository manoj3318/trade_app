import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/money.dart';

/// A position in one stock.
///
/// We store the exact total cost ([invested]) rather than an average price,
/// so repeated buys never accumulate rounding error. The average is derived
/// for display only.
@immutable
class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.invested,
  }) : assert(quantity > 0, 'A holding must have positive quantity');

  final String symbol;
  final int quantity;
  final Money invested;

  Money get averagePrice => invested.divideBy(quantity);

  @override
  bool operator ==(Object other) =>
      other is Holding &&
      other.symbol == symbol &&
      other.quantity == quantity &&
      other.invested == invested;

  @override
  int get hashCode => Object.hash(symbol, quantity, invested);
}
