import 'package:market_pulse/features/watchlist/domain/entities/watchlist.dart';

abstract final class WatchlistCodec {
  static Map<String, Object?> toJson(List<Watchlist> lists) => {
        'version': 1,
        'watchlists': [
          for (final w in lists)
            {'id': w.id, 'name': w.name, 'symbols': w.symbols},
        ],
      };

  /// Unknown symbols are dropped so stale data can't break the UI.
  static List<Watchlist> fromJson(
    Map<String, Object?> json, {
    required bool Function(String symbol) isKnownSymbol,
  }) {
    final raw = json['watchlists'];
    if (raw is! List<Object?>) {
      throw const FormatException('watchlists must be a list');
    }
    return [
      for (final item in raw)
        if (item is Map<String, Object?> &&
            item['id'] is String &&
            item['name'] is String)
          Watchlist(
            id: item['id']! as String,
            name: item['name']! as String,
            symbols: [
              for (final s in (item['symbols'] as List<Object?>?) ?? const [])
                if (s is String && isKnownSymbol(s)) s,
            ],
          ),
    ];
  }
}
