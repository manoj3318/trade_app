import 'package:flutter/material.dart';

import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';
import 'package:market_pulse/features/market/presentation/widgets/quote_tile.dart';

/// A watchlist row: swipe left to remove, drag the handle to reorder.
///
/// The row is keyed by symbol and its price binds to the symbol's shared
/// notifier, so after a reorder each row keeps showing its own stock's
/// price. When removed, the row is disposed and its listener detached.
class WatchlistRow extends StatelessWidget {
  const WatchlistRow({
    super.key,
    required this.stock,
    required this.index,
    required this.onTap,
    required this.onRemove,
  });

  final Stock stock;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss-${stock.symbol}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        color: AppColors.loss.withValues(alpha: 0.85),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Material(
        color: AppColors.background,
        child: QuoteTile(
          stock: stock,
          onTap: onTap,
          trailing: ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.drag_indicator, color: AppColors.neutral),
            ),
          ),
        ),
      ),
    );
  }
}
