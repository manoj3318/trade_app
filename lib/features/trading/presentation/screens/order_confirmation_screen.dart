import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/utils/date_format.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    required this.balanceAfter,
    required this.quantityHeldAfter,
  });

  final TradeOrder order;
  final Money balanceAfter;
  final int quantityHeldAfter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBuy = order.side == OrderSide.buy;
    final color = isBuy ? AppColors.gain : AppColors.loss;
    final pnl = order.realizedPnl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order executed'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Icon(Icons.check_circle, size: 72, color: color),
            const SizedBox(height: 12),
            Text(
              '${order.side.label} ${order.quantity} ${order.symbol}',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Filled at ${order.price.format()}',
              textAlign: TextAlign.center,
              style: AppText.numeric.merge(theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 24),
            _Row('Order value', order.value.format()),
            _Row('Executed at', formatDateTime(order.executedAt)),
            if (pnl != null)
              _Row(
                'Realized P&L',
                pnl.format(showPlusSign: true),
                color: AppColors.forSign(pnl.paise.sign),
              ),
            _Row('Wallet balance', balanceAfter.format()),
            _Row('${order.symbol} held now', '$quantityHeldAfter shares'),
            _Row('Order ID', order.id),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () {
                AppScope.of(context).homeTab.value = 2;
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('View holdings'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.numeric
                  .merge(theme.textTheme.bodyMedium)
                  .copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
