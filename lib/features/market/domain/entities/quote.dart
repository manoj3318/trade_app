import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/money/percent.dart';

enum TickDirection { up, down, flat }

/// A single price snapshot for one symbol.
@immutable
class Quote {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
    required this.direction,
    required this.timestamp,
    required this.sequence,
  });

  final String symbol;

  /// Last traded price.
  final Money ltp;
  final Money previousClose;

  /// Direction versus the previous tick of this symbol.
  final TickDirection direction;
  final DateTime timestamp;

  /// Monotonic feed sequence number; useful to reason about ordering.
  final int sequence;

  Money get change => ltp - previousClose;
  Percent get changePercent =>
      Percent.ratio(change.paise, previousClose.paise);
}
