import 'package:flutter/foundation.dart';

import 'package:market_pulse/features/market/presentation/state/quote_hub.dart';
import 'package:market_pulse/features/portfolio/domain/entities/holding.dart';
import 'package:market_pulse/features/portfolio/domain/services/portfolio_valuation.dart';
import 'package:market_pulse/features/portfolio/presentation/controllers/account_controller.dart';

enum HoldingsSort {
  pnlDesc('P&L (high → low)'),
  symbol('Symbol (A → Z)'),
  currentValueDesc('Current value (high → low)');

  const HoldingsSort(this.label);
  final String label;

  bool get dependsOnPrice => this != symbol;
}

/// Owns the *order* of the holdings list.
///
/// It notifies only when holdings change or when the sort order actually
/// changes (e.g. a row crosses from loss to gain under P&L sort). Ordinary
/// ticks never rebuild the list; each row updates its own numbers.
class HoldingsViewController extends ChangeNotifier {
  HoldingsViewController({
    required AccountController account,
    required QuoteHub quotes,
  })  : _account = account,
        _quotes = quotes {
    _account.addListener(_onAccountChanged);
    _quotes.batches.addListener(_onTicks);
    _order = _computeOrder();
  }

  final AccountController _account;
  final QuoteHub _quotes;
  HoldingsSort _sort = HoldingsSort.pnlDesc;
  List<String> _order = const [];

  HoldingsSort get sort => _sort;

  List<Holding> get holdings => [
        for (final symbol in _order)
          if (_account.account.holdings[symbol] case final holding?) holding,
      ];

  bool get isEmpty => _account.account.holdings.isEmpty;

  /// Valuations at the prices currently on screen.
  List<HoldingValuation> valuations() => [
        for (final h in _account.account.holdings.values)
          HoldingValuation(holding: h, ltp: _quotes.quoteOf(h.symbol).ltp),
      ];

  void setSort(HoldingsSort sort) {
    if (sort == _sort) return;
    _sort = sort;
    _order = _computeOrder();
    notifyListeners();
  }

  void _onAccountChanged() {
    _order = _computeOrder();
    notifyListeners();
  }

  void _onTicks() {
    if (!_sort.dependsOnPrice) return;
    final held = _account.account.holdings;
    if (!_quotes.batches.changedSymbols.any(held.containsKey)) return;
    final next = _computeOrder();
    if (listEquals(next, _order)) return;
    _order = next;
    notifyListeners();
  }

  List<String> _computeOrder() {
    final rows = valuations();
    int bySymbol(HoldingValuation a, HoldingValuation b) =>
        a.holding.symbol.compareTo(b.holding.symbol);
    switch (_sort) {
      case HoldingsSort.pnlDesc:
        rows.sort((a, b) {
          final c = b.pnl.compareTo(a.pnl);
          return c != 0 ? c : bySymbol(a, b);
        });
      case HoldingsSort.currentValueDesc:
        rows.sort((a, b) {
          final c = b.currentValue.compareTo(a.currentValue);
          return c != 0 ? c : bySymbol(a, b);
        });
      case HoldingsSort.symbol:
        rows.sort(bySymbol);
    }
    return List.unmodifiable(rows.map((r) => r.holding.symbol));
  }

  @override
  void dispose() {
    _account.removeListener(_onAccountChanged);
    _quotes.batches.removeListener(_onTicks);
    super.dispose();
  }
}
