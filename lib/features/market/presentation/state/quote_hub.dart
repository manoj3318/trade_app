import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/domain/repositories/market_repository.dart';

typedef FlushScheduler = void Function(VoidCallback flush);

/// Fan-out of the raw tick stream to the UI, one [ValueListenable] per symbol.
///
/// * **One notifier per symbol, shared app-wide.** Every widget showing
///   RELIANCE listens to the same notifier, so two watchlists can never
///   disagree and a reordered row can never show another symbol's tick:
///   rows bind by symbol, not by index.
/// * **Frame coalescing.** Ticks are buffered (latest per symbol wins) and
///   published once per frame. At 100+ ticks/s the UI does at most one
///   rebuild per affected cell per frame instead of one per tick.
/// * **Always current.** Notifiers hold the latest quote whether or not
///   anything is listening, so returning to a screen shows live prices.
class QuoteHub {
  QuoteHub(this._market, {FlushScheduler? scheduler})
      : _schedule = scheduler ?? _nextFrame {
    for (final stock in _market.stocks) {
      _notifiers[stock.symbol] =
          ValueNotifier<Quote>(_market.latestQuote(stock.symbol));
    }
    _subscription = _market.quotes.listen(_onQuote);
  }

  final MarketRepository _market;
  final FlushScheduler _schedule;
  final Map<String, ValueNotifier<Quote>> _notifiers = {};
  final Map<String, Quote> _pending = {};
  final QuoteBatchNotifier _batches = QuoteBatchNotifier();
  StreamSubscription<Quote>? _subscription;
  bool _flushScheduled = false;

  /// Live quote for one symbol.
  ValueListenable<Quote> listen(String symbol) => _notifierFor(symbol);

  /// Latest published quote (what is currently on screen).
  Quote quoteOf(String symbol) => _notifierFor(symbol).value;

  /// Notifies once per published batch; exposes which symbols changed.
  QuoteBatchNotifier get batches => _batches;

  ValueNotifier<Quote> _notifierFor(String symbol) {
    final notifier = _notifiers[symbol];
    if (notifier == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown symbol');
    }
    return notifier;
  }

  void _onQuote(Quote quote) {
    _pending[quote.symbol] = quote;
    if (_flushScheduled) return;
    _flushScheduled = true;
    _schedule(_flush);
  }

  void _flush() {
    _flushScheduled = false;
    if (_pending.isEmpty) return;
    final changed = Set<String>.unmodifiable(_pending.keys);
    for (final quote in _pending.values) {
      _notifiers[quote.symbol]?.value = quote;
    }
    _pending.clear();
    _batches._publish(changed);
  }

  /// Publishes buffered ticks immediately (tests / app shutdown).
  @visibleForTesting
  void flushNow() => _flush();

  Future<void> dispose() async {
    await _subscription?.cancel();
    for (final n in _notifiers.values) {
      n.dispose();
    }
    _batches.dispose();
  }

  static void _nextFrame(VoidCallback flush) {
    SchedulerBinding.instance.scheduleFrameCallback((_) => flush());
  }
}

class QuoteBatchNotifier extends ChangeNotifier {
  Set<String> _changed = const {};

  Set<String> get changedSymbols => _changed;

  void _publish(Set<String> changed) {
    _changed = changed;
    notifyListeners();
  }
}
