import 'package:flutter_test/flutter_test.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/storage/key_value_store.dart';
import 'package:market_pulse/features/portfolio/data/repositories/account_repository_impl.dart';
import 'package:market_pulse/features/portfolio/domain/entities/account.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';
import 'package:market_pulse/features/trading/domain/usecases/place_market_order.dart';
import 'package:market_pulse/features/trading/domain/validation/order_rejection.dart';

import '../../helpers/fake_market_repository.dart';

void main() {
  late FakeMarketRepository market;
  late InMemoryStore store;
  late AccountRepositoryImpl accounts;
  late PlaceMarketOrder place;

  setUp(() {
    market = FakeMarketRepository({'TCS': '3215.75', 'ITC': '405.10'});
    store = InMemoryStore();
    accounts = AccountRepositoryImpl(store, isKnownSymbol: market.isKnownSymbol);
    place = PlaceMarketOrder(market: market, accounts: accounts);
  });

  Future<OrderOutcome> order(String symbol, OrderSide side, String qty) =>
      place(symbol: symbol, side: side, quantityInput: qty);

  test('buy debits qty × LTP at submit and creates a holding', () async {
    market.tick('TCS', '3216.05'); // price moves before submit
    final outcome = await order('TCS', OrderSide.buy, '3');

    expect(outcome, isA<OrderFilled>());
    final filled = outcome as OrderFilled;
    expect(filled.order.price, Money.parse('3216.05'));
    expect(filled.order.value, Money.parse('9648.15'));
    expect(
      accounts.current.balance,
      Account.startingBalance - Money.parse('9648.15'),
    );
    expect(accounts.current.holdings['TCS']!.quantity, 3);
  });

  test('second buy updates quantity and average price', () async {
    await order('ITC', OrderSide.buy, '10'); // 4051.00
    market.tick('ITC', '410.15');
    await order('ITC', OrderSide.buy, '5'); // 2050.75

    final h = accounts.current.holdings['ITC']!;
    expect(h.quantity, 15);
    expect(h.invested, Money.parse('6101.75'));
    expect(h.averagePrice, Money.parse('406.78')); // 406.7833… rounded
  });

  test('blocks buys above available balance', () async {
    final outcome = await order('TCS', OrderSide.buy, '100000');
    expect((outcome as OrderRejected).reason,
        OrderRejection.insufficientBalance);
    expect(accounts.current.balance, Account.startingBalance);
    expect(accounts.current.orders, isEmpty);
  });

  test('blocks selling more than held', () async {
    await order('ITC', OrderSide.buy, '2');
    final outcome = await order('ITC', OrderSide.sell, '3');
    expect((outcome as OrderRejected).reason,
        OrderRejection.insufficientHoldings);
  });

  test('blocks fractional, negative and zero quantity', () async {
    for (final q in ['1.5', '-1', '0']) {
      expect(await order('ITC', OrderSide.buy, q), isA<OrderRejected>());
    }
    expect(accounts.current.orders, isEmpty);
  });

  test('selling everything removes the holding and records P&L', () async {
    await order('ITC', OrderSide.buy, '4'); // 1620.40
    market.tick('ITC', '406.10');
    final outcome = await order('ITC', OrderSide.sell, '4') as OrderFilled;

    expect(accounts.current.holdings.containsKey('ITC'), isFalse);
    expect(outcome.order.realizedPnl, Money.parse('4.00'));
    expect(accounts.current.balance, Account.startingBalance + Money.parse('4'));
  });

  test('partial sell keeps the average price', () async {
    await order('ITC', OrderSide.buy, '3');
    await order('ITC', OrderSide.sell, '1');
    final h = accounts.current.holdings['ITC']!;
    expect(h.quantity, 2);
    expect(h.averagePrice, Money.parse('405.10'));
  });

  test('concurrent submits cannot overspend the balance', () async {
    // Each order costs ~₹6.4L of the ₹10L balance; only one may fill.
    final results = await Future.wait([
      order('TCS', OrderSide.buy, '200'),
      order('TCS', OrderSide.buy, '200'),
    ]);
    expect(results.whereType<OrderFilled>().length, 1);
    expect(accounts.current.balance.isNegative, isFalse);
  });

  test('wallet, holdings and orders survive a restart', () async {
    await order('TCS', OrderSide.buy, '2');
    final reloaded =
        AccountRepositoryImpl(store, isKnownSymbol: market.isKnownSymbol)
            .current;
    expect(reloaded.balance, accounts.current.balance);
    expect(reloaded.holdings['TCS']!.quantity, 2);
    expect(reloaded.orders.single.symbol, 'TCS');
  });

  test('corrupt stored data falls back to a fresh account', () {
    final broken = InMemoryStore({AccountRepositoryImpl.storageKey: '{oops'});
    expect(
      AccountRepositoryImpl(broken, isKnownSymbol: market.isKnownSymbol)
          .current
          .balance,
      Account.startingBalance,
    );
  });
}
