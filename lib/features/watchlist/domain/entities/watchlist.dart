import 'dart:collection';

import 'package:flutter/foundation.dart';

/// An ordered, duplicate-free list of symbols. Immutable: every edit
/// returns a new instance.
@immutable
class Watchlist {
  Watchlist({required this.id, required this.name, List<String> symbols = const []})
      : symbols = List.unmodifiable(LinkedHashSet<String>.of(symbols));

  final String id;
  final String name;
  final List<String> symbols;

  bool get isEmpty => symbols.isEmpty;
  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist rename(String newName) =>
      Watchlist(id: id, name: newName, symbols: symbols);

  Watchlist addAll(Iterable<String> added) =>
      Watchlist(id: id, name: name, symbols: [...symbols, ...added]);

  Watchlist remove(String symbol) => Watchlist(
        id: id,
        name: name,
        symbols: [for (final s in symbols) if (s != symbol) s],
      );

  Watchlist insertAt(int index, String symbol) {
    if (contains(symbol)) return this;
    final next = [...symbols]..insert(index.clamp(0, symbols.length), symbol);
    return Watchlist(id: id, name: name, symbols: next);
  }

  /// Moves the item at [oldIndex] so it ends up at [newIndex] in the
  /// resulting list.
  Watchlist move(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= symbols.length) return this;
    final target = newIndex.clamp(0, symbols.length - 1);
    if (target == oldIndex) return this;
    final next = [...symbols];
    final item = next.removeAt(oldIndex);
    next.insert(target, item);
    return Watchlist(id: id, name: name, symbols: next);
  }
}
