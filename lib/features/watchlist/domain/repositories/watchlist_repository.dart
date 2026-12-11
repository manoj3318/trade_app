import 'package:market_pulse/features/watchlist/domain/entities/watchlist.dart';

abstract interface class WatchlistRepository {
  /// Returns null when nothing has ever been saved (first launch).
  List<Watchlist>? load();

  Future<void> save(List<Watchlist> watchlists);
}
