import 'package:flutter/material.dart';

import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';
import 'package:market_pulse/features/trading/presentation/screens/order_ticket_screen.dart';

abstract final class AppNavigator {
  /// Opens the Buy/Sell ticket pre-filled with [symbol].
  static Future<void> openTicket(
    BuildContext context,
    String symbol, {
    OrderSide side = OrderSide.buy,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderTicketScreen(symbol: symbol, initialSide: side),
      ),
    );
  }
}
