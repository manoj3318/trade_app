import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/utils/id_generator.dart';
import 'package:market_pulse/features/watchlist/domain/entities/watchlist.dart';
import 'package:market_pulse/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:market_pulse/features/watchlist/domain/validators/watchlist_name_validator.dart';

/// Holds all watchlists + the selected one. Every mutation updates memory
/// synchronously (so drag/dismiss animations stay consistent) and then
/// persists in the background, in order.
class WatchlistController extends ChangeNotifier {
  WatchlistController(this._repository, {IdGenerator? ids})
      : _ids = ids ?? IdGenerator() {
    final stored = _repository.load();
    _lists = stored ??
        [
          Watchlist(
            id: _ids.next(),
            name: 'My Watchlist',
            symbols: const ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
          ),
        ];
    _selectedId = _lists.isEmpty ? null : _lists.first.id;
    if (stored == null) _persist();
  }

  final WatchlistRepository _repository;
  final IdGenerator _ids;
  late List<Watchlist> _lists;
  String? _selectedId;
  Future<void> _pendingSave = Future<void>.value();
  String? _lastError;

  List<Watchlist> get watchlists => List.unmodifiable(_lists);
  bool get hasWatchlists => _lists.isNotEmpty;
  String? get lastError => _lastError;

  Watchlist? get selected {
    for (final w in _lists) {
      if (w.id == _selectedId) return w;
    }
    return null;
  }

  String? validateName(String name, {String? exceptId}) =>
      WatchlistNameValidator.validate(
        name,
        _lists.where((w) => w.id != exceptId).map((w) => w.name),
      );

  void select(String id) {
    if (_selectedId == id) return;
    _selectedId = id;
    notifyListeners();
  }

  /// Returns an error message, or null on success.
  String? create(String name) {
    final error = validateName(name);
    if (error != null) return error;
    final list = Watchlist(id: _ids.next(), name: name.trim());
    _lists = [..._lists, list];
    _selectedId = list.id;
    _commit();
    return null;
  }

  String? rename(String id, String name) {
    final error = validateName(name, exceptId: id);
    if (error != null) return error;
    _replace(id, (w) => w.rename(name.trim()));
    return null;
  }

  void delete(String id) {
    final index = _lists.indexWhere((w) => w.id == id);
    if (index < 0) return;
    _lists = [..._lists]..removeAt(index);
    if (_selectedId == id) {
      _selectedId = _lists.isEmpty
          ? null
          : _lists[index.clamp(0, _lists.length - 1)].id;
    }
    _commit();
  }

  void addSymbols(String id, Iterable<String> symbols) =>
      _replace(id, (w) => w.addAll(symbols));

  void removeSymbol(String id, String symbol) =>
      _replace(id, (w) => w.remove(symbol));

  void insertSymbol(String id, int index, String symbol) =>
      _replace(id, (w) => w.insertAt(index, symbol));

  /// [newIndex] uses [ReorderableListView]'s convention (index *before*
  /// the removal), so it is adjusted here.
  void reorder(String id, int oldIndex, int newIndex) {
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    _replace(id, (w) => w.move(oldIndex, target));
  }

  void _replace(String id, Watchlist Function(Watchlist) update) {
    final index = _lists.indexWhere((w) => w.id == id);
    if (index < 0) return;
    final updated = update(_lists[index]);
    if (identical(updated, _lists[index])) return;
    _lists = [..._lists]..[index] = updated;
    _commit();
  }

  void _commit() {
    _lastError = null;
    notifyListeners();
    _persist();
  }

  void _persist() {
    final snapshot = List<Watchlist>.of(_lists);
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _repository.save(snapshot);
      } on Object catch (error) {
        _lastError = 'Could not save watchlists. Changes may be lost.';
        debugPrint('Watchlist save failed: $error');
        notifyListeners();
      }
    });
  }

  /// Completes when all queued writes have finished (used by tests).
  @visibleForTesting
  Future<void> get idle => _pendingSave;
}
