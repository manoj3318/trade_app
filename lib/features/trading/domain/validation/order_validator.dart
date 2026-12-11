import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/portfolio/domain/entities/account.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';
import 'package:market_pulse/features/trading/domain/validation/order_rejection.dart';

/// Funds / holdings checks for an already-parsed quantity.
abstract final class OrderValidator {
  static OrderRejection? validate({
    required OrderSide side,
    required int quantity,
    required Money ltp,
    required Account account,
    required String symbol,
  }) {
    if (quantity <= 0) return OrderRejection.nonPositiveQuantity;
    switch (side) {
      case OrderSide.buy:
        if (ltp * quantity > account.balance) {
          return OrderRejection.insufficientBalance;
        }
      case OrderSide.sell:
        if (quantity > account.quantityHeld(symbol)) {
          return OrderRejection.insufficientHoldings;
        }
    }
    return null;
  }
}
