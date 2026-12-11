import 'package:flutter_test/flutter_test.dart';

import 'package:market_pulse/core/storage/key_value_store.dart';
import 'package:market_pulse/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:market_pulse/features/watchlist/domain/entities/watchlist.dart';
import 'package:market_pulse/features/watchlist/presentation/controllers/watchlist_controller.dart';

const _known = {'RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ITC', 'SBIN'};

WatchlistRepositoryImpl _repo(KeyValueStore store) =>
    WatchlistRepositoryImpl(store, isKnownSymbol: _known.contains);

void main() {
  group('Watchlist entity', () {
    final list = Watchlist(id: 'a', name: 'A', symbols: ['A', 'B', 'C', 'D']);

    test('moves items', () {
      expect(list.move(0, 2).symbols, ['B', 'C', 'A', 'D']);
      expect(list.move(3, 0).symbols, ['D', 'A', 'B', 'C']);
    });

    test('never holds duplicates', () {
      expect(list.addAll(['A', 'E']).symbols, ['A', 'B', 'C', 'D', 'E']);
    });
  });

  group('WatchlistController', () {
    test('first launch seeds a default watchlist', () {
      final c = WatchlistController(_repo(InMemoryStore()));
      expect(c.watchlists, hasLength(1));
      expect(c.selected!.symbols, isNotEmpty);
    });

    test('create / rename / delete with validation', () {
      final c = WatchlistController(_repo(InMemoryStore()));
      expect(c.create('  '), isNotNull);
      expect(c.create('Banks'), isNull);
      expect(c.create('banks'), isNotNull, reason: 'duplicate name');
      final id = c.selected!.id;
      expect(c.rename(id, 'PSU Banks'), isNull);
      expect(c.selected!.name, 'PSU Banks');
      c.delete(id);
      expect(c.watchlists.map((w) => w.name), isNot(contains('PSU Banks')));
    });

    test('reorder uses ReorderableListView index convention', () {
      final c = WatchlistController(_repo(InMemoryStore()));
      final id = c.selected!.id; // RELIANCE, TCS, INFY, HDFCBANK
      c.reorder(id, 0, 3); // drag RELIANCE below INFY
      expect(c.selected!.symbols, ['TCS', 'INFY', 'RELIANCE', 'HDFCBANK']);
    });

    test('restores watchlists, order and removals after restart', () async {
      final store = InMemoryStore();
      final c = WatchlistController(_repo(store));
      final id = c.selected!.id;
      c
        ..reorder(id, 3, 0)
        ..removeSymbol(id, 'TCS')
        ..create('Empty one');
      await c.idle;

      final restored = WatchlistController(_repo(store));
      expect(restored.watchlists, hasLength(2));
      expect(
        restored.watchlists.first.symbols,
        ['HDFCBANK', 'RELIANCE', 'INFY'],
      );
      expect(restored.watchlists.last.isEmpty, isTrue);
    });

    test('deleting every watchlist is remembered', () async {
      final store = InMemoryStore();
      final c = WatchlistController(_repo(store));
      c.delete(c.selected!.id);
      await c.idle;
      expect(WatchlistController(_repo(store)).hasWatchlists, isFalse);
    });

    test('unknown symbols in storage are dropped', () {
      final store = InMemoryStore({
        WatchlistRepositoryImpl.storageKey:
            '{"watchlists":[{"id":"x","name":"X","symbols":["TCS","FOO"]}]}',
      });
      expect(WatchlistController(_repo(store)).selected!.symbols, ['TCS']);
    });
  });
}
