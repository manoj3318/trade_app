import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/money.dart';

enum OrderSide {
  buy,
  sell;

  String get label => this == buy ? 'Buy' : 'Sell';
}

/// An executed (filled) market order.
@immutable
class TradeOrder {
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.executedAt,
    this.realizedPnl,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// LTP at the moment of submission.
  final Money price;
  final DateTime executedAt;

  /// Only for sells: proceeds minus the cost basis of the shares sold.
  final Money? realizedPnl;

  /// quantity × price, exact.
  Money get value => price * quantity;
}
