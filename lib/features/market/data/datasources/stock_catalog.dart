import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/market/data/datasources/mock_market_feed.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';

/// The 10 stocks used throughout the app with their reference (previous
/// close) prices. All prices are multiples of the ₹0.05 tick size.
abstract final class StockCatalog {
  static final List<StockSeed> seeds = List.unmodifiable(<StockSeed>[
    _seed('RELIANCE', 'Reliance Industries', '1452.30'),
    _seed('TCS', 'Tata Consultancy Services', '3215.75'),
    _seed('INFY', 'Infosys', '1588.40'),
    _seed('HDFCBANK', 'HDFC Bank', '1001.85'),
    _seed('ICICIBANK', 'ICICI Bank', '1386.20'),
    _seed('SBIN', 'State Bank of India', '968.55'),
    _seed('ITC', 'ITC', '405.10'),
    _seed('LT', 'Larsen & Toubro', '3998.65'),
    _seed('BHARTIARTL', 'Bharti Airtel', '2087.45'),
    _seed('AXISBANK', 'Axis Bank', '1264.90'),
  ]);

  static StockSeed _seed(String symbol, String name, String close) =>
      StockSeed(
        stock: Stock(symbol: symbol, name: name),
        previousClose: Money.parse(close),
      );
}
