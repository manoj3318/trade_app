import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/storage/key_value_store.dart';
import 'package:market_pulse/features/market/presentation/state/quote_hub.dart';
import 'package:market_pulse/features/portfolio/data/repositories/account_repository_impl.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';
import 'package:market_pulse/features/portfolio/domain/services/portfolio_valuation.dart';
import 'package:market_pulse/features/portfolio/presentation/controllers/account_controller.dart';
import 'package:market_pulse/features/portfolio/presentation/controllers/holdings_view_controller.dart';
import 'package:market_pulse/features/trading/domain/usecases/place_market_order.dart';

import '../../helpers/fake_market_repository.dart';

void main() {
  late FakeMarketRepository market;
  late List<VoidCallback> scheduled;
  late QuoteHub hub;
  late AccountController account;
  late HoldingsViewController holdings;
  late PlaceMarketOrder place;

  void frame() {
    final callbacks = List.of(scheduled);
    scheduled.clear();
    for (final c in callbacks) {
      c();
    }
  }

  setUp(() async {
    market = FakeMarketRepository({'TCS': '100.00', 'ITC': '100.00'});
    scheduled = [];
    hub = QuoteHub(market, scheduler: scheduled.add);
    final repo = AccountRepositoryImpl(
      InMemoryStore(),
      isKnownSymbol: market.isKnownSymbol,
    );
    account = AccountController(repo);
    holdings = HoldingsViewController(account: account, quotes: hub);
    place = PlaceMarketOrder(market: market, accounts: repo);
    await place(symbol: 'TCS', side: OrderSide.buy, quantityInput: '10');
    await place(symbol: 'ITC', side: OrderSide.buy, quantityInput: '10');
    await pumpEventQueue();
  });

  test('defaults to P&L descending and reorders when a row crosses', () {
    market.tick('TCS', '101.00'); // TCS +10
    market.tick('ITC', '99.00'); // ITC -10
    frame();
    expect(holdings.holdings.map((h) => h.symbol), ['TCS', 'ITC']);

    var notified = 0;
    holdings.addListener(() => notified++);
    market.tick('ITC', '102.00'); // ITC crosses from loss to gain (+20)
    frame();
    expect(holdings.holdings.map((h) => h.symbol), ['ITC', 'TCS']);
    expect(notified, 1);

    market.tick('ITC', '102.05'); // same order -> list not rebuilt
    frame();
    expect(notified, 1);
  });

  test('summary equals the sum of the rows', () {
    market.tick('TCS', '103.35');
    market.tick('ITC', '97.65');
    frame();
    final rows = holdings.valuations();
    final totals = PortfolioTotals.of(rows);
    final sumPnl = rows.fold(Money.zero, (a, r) => a + r.pnl);
    expect(totals.pnl, sumPnl);
    expect(totals.pnl, Money.parse('10.00'));
  });

  test('sort by symbol ignores ticks', () {
    holdings.setSort(HoldingsSort.symbol);
    var notified = 0;
    holdings.addListener(() => notified++);
    market.tick('ITC', '150.00');
    frame();
    expect(notified, 0);
    expect(holdings.holdings.map((h) => h.symbol), ['ITC', 'TCS']);
  });
}
