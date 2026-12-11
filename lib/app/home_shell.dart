import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/features/market/presentation/screens/market_screen.dart';
import 'package:market_pulse/features/portfolio/presentation/screens/holdings_screen.dart';
import 'package:market_pulse/features/watchlist/presentation/screens/watchlist_screen.dart';

/// Bottom navigation. An [IndexedStack] keeps every tab alive; since all
/// prices come from always-current shared notifiers, switching back to a
/// tab shows live prices immediately.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = AppScope.of(context).homeTab;
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(
          index: index,
          children: const [
            MarketScreen(),
            WatchlistScreen(),
            HoldingsScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => tab.value = i,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              label: 'Markets',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmarks_outlined),
              selectedIcon: Icon(Icons.bookmarks),
              label: 'Watchlists',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Holdings',
            ),
          ],
        ),
      ),
    );
  }
}
