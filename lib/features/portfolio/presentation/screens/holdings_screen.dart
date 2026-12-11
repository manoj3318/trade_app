import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/navigation/app_navigator.dart';
import 'package:market_pulse/app/widgets/wallet_chip.dart';
import 'package:market_pulse/core/widgets/empty_state.dart';
import 'package:market_pulse/features/portfolio/presentation/controllers/holdings_view_controller.dart';
import 'package:market_pulse/features/portfolio/presentation/screens/order_history_screen.dart';
import 'package:market_pulse/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:market_pulse/features/portfolio/presentation/widgets/portfolio_summary_card.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).holdings;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Holdings'),
        actions: [
          const WalletChip(),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => PopupMenuButton<HoldingsSort>(
              tooltip: 'Sort',
              icon: const Icon(Icons.sort),
              initialValue: controller.sort,
              onSelected: controller.setSort,
              itemBuilder: (_) => [
                for (final s in HoldingsSort.values)
                  CheckedPopupMenuItem(
                    value: s,
                    checked: s == controller.sort,
                    child: Text(s.label),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Order history',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OrderHistoryScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const PortfolioSummaryCard(),
          Expanded(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                if (controller.isEmpty) {
                  return EmptyState(
                    icon: Icons.pie_chart_outline,
                    title: 'No holdings yet',
                    message:
                        'Buy a stock from Markets or a watchlist and it will '
                        'show up here with live P&L.',
                    actionLabel: 'Go to Markets',
                    onAction: () => AppScope.of(context).homeTab.value = 0,
                  );
                }
                final holdings = controller.holdings;
                return ListView.separated(
                  itemCount: holdings.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final holding = holdings[index];
                    return HoldingRow(
                      key: ValueKey(holding.symbol),
                      holding: holding,
                      onTap: () =>
                          AppNavigator.openTicket(context, holding.symbol),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
