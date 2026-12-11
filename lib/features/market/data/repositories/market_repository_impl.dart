import 'package:market_pulse/features/market/data/datasources/mock_market_feed.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';
import 'package:market_pulse/features/market/domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl({
    required MockMarketFeed feed,
    required List<StockSeed> seeds,
  })  : _feed = feed,
        stocks = List.unmodifiable(seeds.map((s) => s.stock)),
        _bySymbol = {for (final s in seeds) s.stock.symbol: s.stock};

  final MockMarketFeed _feed;
  final Map<String, Stock> _bySymbol;

  @override
  final List<Stock> stocks;

  @override
  Stock stockFor(String symbol) {
    final stock = _bySymbol[symbol];
    if (stock == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown symbol');
    }
    return stock;
  }

  @override
  bool isKnownSymbol(String symbol) => _bySymbol.containsKey(symbol);

  @override
  Stream<Quote> get quotes => _feed.ticks;

  @override
  Quote latestQuote(String symbol) => _feed.latest(symbol);

  @override
  bool get isStreaming => _feed.isRunning;

  @override
  void start() => _feed.start();

  @override
  void pause() => _feed.stop();

  @override
  double get ticksPerSecondPerStock => _feed.ticksPerSecondPerStock;

  @override
  void setTicksPerSecondPerStock(double value) =>
      _feed.ticksPerSecondPerStock = value;

  @override
  Future<void> dispose() => _feed.dispose();
}
