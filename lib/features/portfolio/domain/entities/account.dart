import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/portfolio/domain/entities/holding.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';

/// Wallet balance, holdings and order history, persisted as one unit so an
/// order can never debit the wallet without creating the holding (or vice
/// versa).
@immutable
class Account {
  Account({
    required this.balance,
    required Map<String, Holding> holdings,
    required List<TradeOrder> orders,
  })  : holdings = Map.unmodifiable(holdings),
        orders = List.unmodifiable(orders);

  factory Account.initial() => Account(
        balance: startingBalance,
        holdings: const {},
        orders: const [],
      );

  /// ₹10,00,000.00 of simulated margin.
  static const Money startingBalance = Money.paise(100000000);

  final Money balance;
  final Map<String, Holding> holdings;

  /// Newest first.
  final List<TradeOrder> orders;

  int quantityHeld(String symbol) => holdings[symbol]?.quantity ?? 0;

  Account copyWith({
    Money? balance,
    Map<String, Holding>? holdings,
    List<TradeOrder>? orders,
  }) =>
      Account(
        balance: balance ?? this.balance,
        holdings: holdings ?? this.holdings,
        orders: orders ?? this.orders,
      );
}
