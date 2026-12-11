import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/features/portfolio/domain/services/portfolio_valuation.dart';
import 'package:market_pulse/features/portfolio/presentation/widgets/holding_row.dart';

/// Totals at the top of Holdings.
///
/// Recomputed from the same [QuoteHub] values the rows are bound to, in the
/// same frame the rows update, so it always equals the sum of the rows.
class PortfolioSummaryCard extends StatefulWidget {
  const PortfolioSummaryCard({super.key});

  @override
  State<PortfolioSummaryCard> createState() => _PortfolioSummaryCardState();
}

class _PortfolioSummaryCardState extends State<PortfolioSummaryCard> {
  Listenable? _listenable;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final deps = AppScope.of(context);
    _listenable ??= Listenable.merge([deps.account, deps.quotes.batches]);
  }

  @override
  Widget build(BuildContext context) {
    final holdings = AppScope.of(context).holdings;
    return ListenableBuilder(
      listenable: _listenable!,
      builder: (context, _) {
        final totals = PortfolioTotals.of(holdings.valuations());
        final sign = totals.pnl.paise.sign;
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: LabeledAmount(
                      label: 'Invested',
                      amount: totals.invested,
                    ),
                  ),
                  Expanded(
                    child: LabeledAmount(
                      label: 'Current value',
                      amount: totals.currentValue,
                      crossAxisAlignment: CrossAxisAlignment.end,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: LabeledAmount(
                  label: 'Total P&L',
                  amount: totals.pnl,
                  sign: sign,
                  trailing: '(${totals.pnlPercent.format()})',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
