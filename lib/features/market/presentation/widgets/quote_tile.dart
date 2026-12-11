import 'package:flutter/material.dart';

import 'package:market_pulse/app/theme/app_theme.dart';
import 'package:market_pulse/core/widgets/signed_text.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';
import 'package:market_pulse/features/market/presentation/widgets/live_quote_builder.dart';
import 'package:market_pulse/features/market/presentation/widgets/price_flash.dart';

/// Dense market row: symbol/name on the left, LTP + change on the right.
///
/// The static parts (symbol, name, tap target) are built once; only the
/// price column listens to the symbol's quote. Wrapped in a
/// [RepaintBoundary] so a flash repaints just this row.
class QuoteTile extends StatelessWidget {
  const QuoteTile({
    super.key,
    required this.stock,
    this.onTap,
    this.leading,
    this.trailing,
  });

  final Stock stock;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 8)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stock.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ),
              LiveQuoteBuilder(
                symbol: stock.symbol,
                builder: (context, quote) => QuotePriceColumn(quote: quote),
              ),
              if (trailing != null) ...[const SizedBox(width: 4), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class QuotePriceColumn extends StatelessWidget {
  const QuotePriceColumn({super.key, required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sign = quote.change.paise.sign;
    return PriceFlash(
      quote: quote,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              quote.ltp.format(),
              style: AppText.numeric.merge(
                theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 2),
            SignedText(
              '${quote.change.format(showPlusSign: true, withSymbol: false)}'
              '  (${quote.changePercent.format()})',
              sign: sign,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
