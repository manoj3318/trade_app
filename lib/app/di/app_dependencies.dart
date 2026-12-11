import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/storage/key_value_store.dart';
import 'package:market_pulse/features/market/data/datasources/mock_market_feed.dart';
import 'package:market_pulse/features/market/data/datasources/stock_catalog.dart';
import 'package:market_pulse/features/market/data/repositories/market_repository_impl.dart';
import 'package:market_pulse/features/market/domain/repositories/market_repository.dart';
import 'package:market_pulse/features/market/presentation/state/quote_hub.dart';
import 'package:market_pulse/features/portfolio/data/repositories/account_repository_impl.dart';
import 'package:market_pulse/features/portfolio/presentation/controllers/account_controller.dart';
import 'package:market_pulse/features/portfolio/presentation/controllers/holdings_view_controller.dart';
import 'package:market_pulse/features/trading/domain/usecases/place_market_order.dart';
import 'package:market_pulse/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:market_pulse/features/watchlist/presentation/controllers/watchlist_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: the only place that knows about concrete classes.
class AppDependencies {
  AppDependencies._({
    required this.market,
    required this.quotes,
    required this.account,
    required this.holdings,
    required this.watchlists,
    required this.placeOrder,
  });

  /// Wires everything up. [store] can be injected for tests.
  static Future<AppDependencies> create({KeyValueStore? store}) async {
    final storage = store ?? await _openStore();

    final market = MarketRepositoryImpl(
      feed: MockMarketFeed(seeds: StockCatalog.seeds),
      seeds: StockCatalog.seeds,
    );
    final quotes = QuoteHub(market);
    final accountRepository = AccountRepositoryImpl(
      storage,
      isKnownSymbol: market.isKnownSymbol,
    );
    final account = AccountController(accountRepository);

    final deps = AppDependencies._(
      market: market,
      quotes: quotes,
      account: account,
      holdings: HoldingsViewController(account: account, quotes: quotes),
      watchlists: WatchlistController(
        WatchlistRepositoryImpl(
          storage,
          isKnownSymbol: market.isKnownSymbol,
        ),
      ),
      placeOrder: PlaceMarketOrder(
        market: market,
        accounts: accountRepository,
      ),
    );
    market.start();
    return deps;
  }

  static Future<KeyValueStore> _openStore() async {
    try {
      return SharedPreferencesStore(await SharedPreferences.getInstance());
    } on Object catch (error) {
      // Keep the app usable; data just won't survive a restart.
      debugPrint('Persistent storage unavailable, using memory: $error');
      return InMemoryStore();
    }
  }

  final MarketRepository market;
  final QuoteHub quotes;
  final AccountController account;
  final HoldingsViewController holdings;
  final WatchlistController watchlists;
  final PlaceMarketOrder placeOrder;

  /// Selected bottom-navigation tab (0 Markets, 1 Watchlists, 2 Holdings).
  final ValueNotifier<int> homeTab = ValueNotifier<int>(0);

  Future<void> dispose() async {
    holdings.dispose();
    watchlists.dispose();
    account.dispose();
    homeTab.dispose();
    await quotes.dispose();
    await market.dispose();
  }
}
