import 'dart:async';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';
import 'package:market_pulse/features/market/domain/repositories/market_repository.dart';

/// Deterministic market for tests: prices only change when [tick] is called.
class FakeMarketRepository implements MarketRepository {
  FakeMarketRepository(Map<String, String> prices) {
    for (final MapEntry(key: symbol, value: price) in prices.entries) {
      final money = Money.parse(price);
      _quotes[symbol] = Quote(
        symbol: symbol,
        ltp: money,
        previousClose: money,
        direction: TickDirection.flat,
        timestamp: DateTime(2026),
        sequence: 0,
      );
    }
  }

  final Map<String, Quote> _quotes = {};
  final StreamController<Quote> _controller =
      StreamController<Quote>.broadcast(sync: true);
  int _seq = 0;

  void tick(String symbol, String price) {
    final prev = _quotes[symbol]!;
    final ltp = Money.parse(price);
    final q = Quote(
      symbol: symbol,
      ltp: ltp,
      previousClose: prev.previousClose,
      direction: ltp > prev.ltp ? TickDirection.up : TickDirection.down,
      timestamp: DateTime(2026),
      sequence: ++_seq,
    );
    _quotes[symbol] = q;
    _controller.add(q);
  }

  @override
  List<Stock> get stocks => [
        for (final s in _quotes.keys) Stock(symbol: s, name: s),
      ];

  @override
  Stock stockFor(String symbol) => Stock(symbol: symbol, name: symbol);

  @override
  bool isKnownSymbol(String symbol) => _quotes.containsKey(symbol);

  @override
  Stream<Quote> get quotes => _controller.stream;

  @override
  Quote latestQuote(String symbol) => _quotes[symbol]!;

  @override
  bool get isStreaming => true;

  @override
  void start() {}

  @override
  void pause() {}

  @override
  double get ticksPerSecondPerStock => 1;

  @override
  void setTicksPerSecondPerStock(double value) {}

  @override
  Future<void> dispose() => _controller.close();
}
