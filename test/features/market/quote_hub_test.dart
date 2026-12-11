import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/market/data/datasources/mock_market_feed.dart';
import 'package:market_pulse/features/market/data/datasources/stock_catalog.dart';
import 'package:market_pulse/features/market/presentation/state/quote_hub.dart';

import '../../helpers/fake_market_repository.dart';

void main() {
  group('QuoteHub', () {
    late FakeMarketRepository market;
    late List<VoidCallback> scheduled;
    late QuoteHub hub;

    setUp(() {
      market = FakeMarketRepository({'TCS': '100.00', 'ITC': '200.00'});
      scheduled = [];
      hub = QuoteHub(market, scheduler: scheduled.add);
    });

    void frame() {
      final callbacks = List.of(scheduled);
      scheduled.clear();
      for (final c in callbacks) {
        c();
      }
    }

    test('coalesces many ticks into one update per frame', () {
      var tcsUpdates = 0;
      var itcUpdates = 0;
      hub.listen('TCS').addListener(() => tcsUpdates++);
      hub.listen('ITC').addListener(() => itcUpdates++);

      for (var i = 1; i <= 50; i++) {
        market.tick('TCS', '${100 + i}.00');
      }
      expect(scheduled, hasLength(1));
      frame();

      expect(tcsUpdates, 1);
      expect(itcUpdates, 0, reason: 'untouched symbols must not notify');
      expect(hub.quoteOf('TCS').ltp, Money.parse('150.00'));
      expect(hub.batches.changedSymbols, {'TCS'});
    });

    test('every listener of a symbol sees the same quote', () {
      market.tick('ITC', '201.50');
      frame();
      expect(identical(hub.listen('ITC'), hub.listen('ITC')), isTrue);
      expect(hub.listen('ITC').value.ltp, Money.parse('201.50'));
    });
  });

  group('MockMarketFeed', () {
    test('prices stay positive and on the ₹0.05 tick grid', () {
      final feed = MockMarketFeed(seeds: StockCatalog.seeds);
      for (var i = 0; i < 20000; i++) {
        final q = feed.emitTick();
        expect(q.ltp.paise % 5, 0);
        expect(q.ltp.isPositive, isTrue);
      }
      unawaited(feed.dispose());
    });

    test('tick rate is configurable and clamped', () {
      final feed = MockMarketFeed(
        seeds: StockCatalog.seeds,
        ticksPerSecondPerStock: 5,
      );
      expect(feed.tickInterval, const Duration(milliseconds: 20));
      feed.ticksPerSecondPerStock = 1000;
      expect(feed.ticksPerSecondPerStock, 20);
      unawaited(feed.dispose());
    });
  });
}
