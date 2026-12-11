import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';

/// The single source of price data for the entire app.
abstract interface class MarketRepository {
  /// The tradable universe, in display order.
  List<Stock> get stocks;

  Stock stockFor(String symbol);
  bool isKnownSymbol(String symbol);

  /// Every tick for every symbol, as it happens.
  Stream<Quote> get quotes;

  /// The latest quote right now. Orders execute at this price.
  Quote latestQuote(String symbol);

  bool get isStreaming;
  void start();
  void pause();

  double get ticksPerSecondPerStock;
  void setTicksPerSecondPerStock(double value);

  Future<void> dispose();
}
