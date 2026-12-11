import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/money/percent.dart';
import 'package:market_pulse/features/portfolio/domain/entities/holding.dart';

/// Live valuation of one holding at a given LTP. Pure integer math.
@immutable
class HoldingValuation {
  const HoldingValuation({required this.holding, required this.ltp});

  final Holding holding;
  final Money ltp;

  Money get currentValue => ltp * holding.quantity;
  Money get pnl => currentValue - holding.invested;
  Percent get pnlPercent => Percent.ratio(pnl.paise, holding.invested.paise);
}

/// Portfolio totals. Built from the same per-row values the list shows, so
/// the summary always equals the sum of the rows.
@immutable
class PortfolioTotals {
  const PortfolioTotals({required this.invested, required this.currentValue});

  factory PortfolioTotals.of(Iterable<HoldingValuation> rows) {
    var invested = Money.zero;
    var current = Money.zero;
    for (final row in rows) {
      invested += row.holding.invested;
      current += row.currentValue;
    }
    return PortfolioTotals(invested: invested, currentValue: current);
  }

  final Money invested;
  final Money currentValue;

  Money get pnl => currentValue - invested;
  Percent get pnlPercent => Percent.ratio(pnl.paise, invested.paise);
}
