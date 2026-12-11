import 'package:flutter/material.dart';

import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/widgets/signed_text.dart';
import 'package:market_pulse/features/market/presentation/widgets/live_quote_builder.dart';
import 'package:market_pulse/features/market/presentation/widgets/price_flash.dart';
import 'package:market_pulse/features/portfolio/domain/entities/holding.dart';
import 'package:market_pulse/features/portfolio/domain/services/portfolio_valuation.dart';

/// One holding. Static facts (symbol, qty, avg) come from [holding]; the
/// live numbers (LTP, value, P&L) rebuild only when this symbol ticks.
class HoldingRow extends StatelessWidget {
  const HoldingRow({super.key, required this.holding, this.onTap});

  final Holding holding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.outline,
    );
    return RepaintBoundary(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: LiveQuoteBuilder(
            symbol: holding.symbol,
            builder: (context, quote) {
              final v = HoldingValuation(holding: holding, ltp: quote.ltp);
              final sign = v.pnl.paise.sign;
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          holding.symbol,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      SignedText(
                        v.pnl.format(showPlusSign: true),
                        sign: sign,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${holding.quantity} qty · avg '
                          '${holding.averagePrice.format()}',
                          style: AppText.numeric.merge(muted),
                        ),
                      ),
                      SignedText(
                        v.pnlPercent.format(),
                        sign: sign,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('LTP ', style: muted),
                      PriceFlash(
                        quote: quote,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            quote.ltp.format(),
                            style:
                                AppText.numeric.merge(theme.textTheme.bodySmall),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text('Value ', style: muted),
                      Text(
                        v.currentValue.format(),
                        style: AppText.numeric.merge(theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Small label/value pair used in summaries and confirmations.
class LabeledAmount extends StatelessWidget {
  const LabeledAmount({
    super.key,
    required this.label,
    required this.amount,
    this.sign,
    this.trailing,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final String label;
  final Money amount;
  final int? sign;
  final String? trailing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = '${amount.format(showPlusSign: sign != null)}'
        '${trailing == null ? '' : '  $trailing'}';
    final style = theme.textTheme.titleSmall
        ?.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        const SizedBox(height: 2),
        if (sign == null)
          Text(text, style: AppText.numeric.merge(style))
        else
          SignedText(text, sign: sign!, style: style),
      ],
    );
  }
}
