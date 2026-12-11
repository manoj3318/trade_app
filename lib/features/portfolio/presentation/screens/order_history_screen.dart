import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/core/utils/date_format.dart';
import 'package:market_pulse/core/widgets/empty_state.dart';
import 'package:market_pulse/core/widgets/signed_text.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: ListenableBuilder(
        listenable: account,
        builder: (context, _) {
          final orders = account.account.orders;
          if (orders.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Executed buy and sell orders will be listed here.',
            );
          }
          return ListView.separated(
            itemCount: orders.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => _OrderTile(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBuy = order.side == OrderSide.buy;
    final pnl = order.realizedPnl;
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor:
            (isBuy ? AppColors.gain : AppColors.loss).withValues(alpha: 0.15),
        child: Text(
          isBuy ? 'B' : 'S',
          style: TextStyle(
            color: isBuy ? AppColors.gain : AppColors.loss,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(
        '${order.side.label} ${order.quantity} ${order.symbol}',
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        '@ ${order.price.format()} · ${formatDateTime(order.executedAt)}',
        style: AppText.numeric,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(order.value.format(), style: AppText.numeric),
          if (pnl != null)
            SignedText(
              'P&L ${pnl.format(showPlusSign: true)}',
              sign: pnl.paise.sign,
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
