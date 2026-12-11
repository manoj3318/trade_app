/// Tunables for the mock market-data feed.
///
/// The default rate can be overridden at launch without code changes:
/// `flutter run --dart-define=TICKS_PER_SECOND_PER_STOCK=10`
/// It can also be changed live from the Markets screen (tune icon).
abstract final class FeedConfig {
  static const double minTicksPerSecondPerStock = 0.5;
  static const double maxTicksPerSecondPerStock = 20;

  /// 10 ticks/s per stock = 100 ticks/s across the 10 stocks.
  static const double stressTicksPerSecondPerStock = 10;

  static const String _override =
      String.fromEnvironment('TICKS_PER_SECOND_PER_STOCK');

  static double get defaultTicksPerSecondPerStock =>
      double.tryParse(_override) ?? 2;

  /// NSE tick size: prices always move in multiples of ₹0.05.
  static const int tickSizePaise = 5;
}
