import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';

/// Rebuilds only [builder]'s subtree when [symbol] ticks.
class LiveQuoteBuilder extends StatelessWidget {
  const LiveQuoteBuilder({
    super.key,
    required this.symbol,
    required this.builder,
  });

  final String symbol;
  final Widget Function(BuildContext context, Quote quote) builder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Quote>(
      valueListenable: AppScope.of(context).quotes.listen(symbol),
      builder: (context, quote, _) => builder(context, quote),
    );
  }
}
