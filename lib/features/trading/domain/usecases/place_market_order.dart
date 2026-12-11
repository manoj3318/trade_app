import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/utils/id_generator.dart';
import 'package:market_pulse/features/market/domain/repositories/market_repository.dart';
import 'package:market_pulse/features/portfolio/domain/entities/account.dart';
import 'package:market_pulse/features/portfolio/domain/entities/holding.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';
import 'package:market_pulse/features/portfolio/domain/repositories/account_repository.dart';
import 'package:market_pulse/features/trading/domain/validation/order_rejection.dart';
import 'package:market_pulse/features/trading/domain/validation/order_validator.dart';
import 'package:market_pulse/features/trading/domain/validation/quantity_parser.dart';

sealed class OrderOutcome {
  const OrderOutcome();
}

final class OrderFilled extends OrderOutcome {
  const OrderFilled({required this.order, required this.account});
  final TradeOrder order;
  final Account account;
}

final class OrderRejected extends OrderOutcome {
  const OrderRejected(this.reason, {this.executionPrice});
  final OrderRejection reason;

  /// The price it would have filled at, if the rejection was price-based.
  final Money? executionPrice;
}

/// Executes a simulated market order at the LTP at the moment of submission.
///
/// Calls are serialized, so two rapid submits can't both spend the same
/// balance. Validation is re-run here against the fresh price even though
/// the ticket validated live — the price may have moved since.
class PlaceMarketOrder {
  PlaceMarketOrder({
    required MarketRepository market,
    required AccountRepository accounts,
    IdGenerator? ids,
    DateTime Function()? clock,
  })  : _market = market,
        _accounts = accounts,
        _ids = ids ?? IdGenerator(),
        _clock = clock ?? DateTime.now;

  final MarketRepository _market;
  final AccountRepository _accounts;
  final IdGenerator _ids;
  final DateTime Function() _clock;
  Future<void> _tail = Future<void>.value();

  Future<OrderOutcome> call({
    required String symbol,
    required OrderSide side,
    required String quantityInput,
  }) {
    final result = _tail.then((_) => _execute(symbol, side, quantityInput));
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<OrderOutcome> _execute(
    String symbol,
    OrderSide side,
    String quantityInput,
  ) async {
    if (!_market.isKnownSymbol(symbol)) {
      return const OrderRejected(OrderRejection.unknownSymbol);
    }
    final parsed = QuantityParser.parse(quantityInput);
    final quantity = parsed.quantity;
    if (quantity == null) return OrderRejected(parsed.error!);

    // Price is captured *now*, at submission.
    final price = _market.latestQuote(symbol).ltp;
    final account = _accounts.current;
    final rejection = OrderValidator.validate(
      side: side,
      quantity: quantity,
      ltp: price,
      account: account,
      symbol: symbol,
    );
    if (rejection != null) {
      return OrderRejected(rejection, executionPrice: price);
    }

    final (next, order) = applyFill(
      account: account,
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      id: _ids.next(),
      executedAt: _clock(),
    );
    try {
      await _accounts.save(next);
    } on Object catch (error) {
      debugPrint('Order persistence failed: $error');
      return const OrderRejected(OrderRejection.persistenceFailed);
    }
    return OrderFilled(order: order, account: next);
  }

  /// Pure state transition for a fill. Assumes validation already passed.
  @visibleForTesting
  static (Account, TradeOrder) applyFill({
    required Account account,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Money price,
    required String id,
    required DateTime executedAt,
  }) {
    final value = price * quantity;
    final holdings = Map<String, Holding>.of(account.holdings);
    final existing = holdings[symbol];
    Money balance;
    Money? realized;

    switch (side) {
      case OrderSide.buy:
        balance = account.balance - value;
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: (existing?.quantity ?? 0) + quantity,
          invested: (existing?.invested ?? Money.zero) + value,
        );
      case OrderSide.sell:
        final held = existing!;
        balance = account.balance + value;
        final remaining = held.quantity - quantity;
        // Remaining cost basis is pro-rated, so avg price is unchanged
        // (to the paisa) and the realized P&L uses the exact cost removed.
        final remainingCost = remaining == 0
            ? Money.zero
            : (held.invested * remaining).divideBy(held.quantity);
        realized = value - (held.invested - remainingCost);
        if (remaining == 0) {
          holdings.remove(symbol);
        } else {
          holdings[symbol] = Holding(
            symbol: symbol,
            quantity: remaining,
            invested: remainingCost,
          );
        }
    }

    final order = TradeOrder(
      id: id,
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      executedAt: executedAt,
      realizedPnl: realized,
    );
    return (
      account.copyWith(
        balance: balance,
        holdings: holdings,
        orders: [order, ...account.orders],
      ),
      order,
    );
  }
}
