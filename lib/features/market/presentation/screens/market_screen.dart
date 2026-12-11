import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/navigation/app_navigator.dart';
import 'package:market_pulse/app/widgets/wallet_chip.dart';
import 'package:market_pulse/features/market/presentation/widgets/feed_settings_sheet.dart';
import 'package:market_pulse/features/market/presentation/widgets/quote_tile.dart';

/// Live overview of all 10 stocks.
///
/// The list itself is built once; each row's price column subscribes to its
/// own symbol, so a tick rebuilds exactly one small subtree.
class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final stocks = deps.market.stocks;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Markets'),
        actions: [
          const WalletChip(),
          IconButton(
            tooltip: 'Feed settings',
            icon: const Icon(Icons.tune),
            onPressed: () => FeedSettingsSheet.show(context, deps.market),
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: stocks.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final stock = stocks[index];
          return QuoteTile(
            key: ValueKey(stock.symbol),
            stock: stock,
            onTap: () => AppNavigator.openTicket(context, stock.symbol),
          );
        },
      ),
    );
  }
}
