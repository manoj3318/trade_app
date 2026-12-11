import 'package:flutter/material.dart';

import 'package:market_pulse/features/market/domain/entities/stock.dart';

/// Multi-select picker over the 10 tradable stocks. Stocks already in the
/// watchlist are shown as added and can't be selected twice.
class StockPickerSheet extends StatefulWidget {
  const StockPickerSheet({
    super.key,
    required this.stocks,
    required this.alreadyAdded,
  });

  final List<Stock> stocks;
  final Set<String> alreadyAdded;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<Stock> stocks,
    required Set<String> alreadyAdded,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          StockPickerSheet(stocks: stocks, alreadyAdded: alreadyAdded),
    );
  }

  @override
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  final List<String> _selected = [];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remaining =
        widget.stocks.length - widget.alreadyAdded.length;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Add stocks', style: theme.textTheme.titleLarge),
                  ),
                  Text(
                    remaining == 0 ? 'All added' : '$remaining available',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final stock in widget.stocks)
                    _tile(stock, widget.alreadyAdded.contains(stock.symbol)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(List.of(_selected)),
                child: Text(
                  _selected.isEmpty
                      ? 'Select stocks'
                      : 'Add ${_selected.length} '
                          '${_selected.length == 1 ? 'stock' : 'stocks'}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Stock stock, bool added) {
    return CheckboxListTile(
      dense: true,
      value: added || _selected.contains(stock.symbol),
      onChanged: added
          ? null
          : (checked) => setState(() {
                if (checked ?? false) {
                  _selected.add(stock.symbol);
                } else {
                  _selected.remove(stock.symbol);
                }
              }),
      title: Text(stock.symbol),
      subtitle: Text(added ? '${stock.name} · already added' : stock.name),
    );
  }
}
