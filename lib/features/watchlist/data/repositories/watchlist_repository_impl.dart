import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/storage/key_value_store.dart';
import 'package:market_pulse/features/watchlist/data/models/watchlist_codec.dart';
import 'package:market_pulse/features/watchlist/domain/entities/watchlist.dart';
import 'package:market_pulse/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._store, {required this.isKnownSymbol});

  static const String storageKey = 'watchlists.v1';

  final KeyValueStore _store;
  final bool Function(String symbol) isKnownSymbol;

  @override
  List<Watchlist>? load() {
    final raw = _store.read(storageKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Root is not an object');
      }
      return WatchlistCodec.fromJson(decoded, isKnownSymbol: isKnownSymbol);
    } on Object catch (error) {
      debugPrint('Discarding unreadable watchlists: $error');
      return null;
    }
  }

  @override
  Future<void> save(List<Watchlist> watchlists) =>
      _store.write(storageKey, jsonEncode(WatchlistCodec.toJson(watchlists)));
}
