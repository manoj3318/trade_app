import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/config/feed_config.dart';
import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/market/domain/entities/quote.dart';
import 'package:market_pulse/features/market/domain/entities/stock.dart';

@immutable
class StockSeed {
  const StockSeed({required this.stock, required this.previousClose});

  final Stock stock;
  final Money previousClose;
}

/// Simulated exchange feed.
///
/// A single periodic timer fires `rate × stocks` times per second; each fire
/// moves one randomly chosen symbol by 1–3 tick sizes (scaled for higher
/// priced stocks). Prices mean-revert once they drift ±4% from the previous
/// close so a long session stays believable. All price math is integer paise.
class MockMarketFeed {
  MockMarketFeed({
    required List<StockSeed> seeds,
    double? ticksPerSecondPerStock,
    Random? random,
    DateTime Function()? clock,
  })  : assert(seeds.isNotEmpty, 'Feed needs at least one stock'),
        _random = random ?? Random(),
        _clock = clock ?? DateTime.now,
        _symbols = List.unmodifiable(seeds.map((s) => s.stock.symbol)),
        _ticksPerSecondPerStock = _clamp(
          ticksPerSecondPerStock ?? FeedConfig.defaultTicksPerSecondPerStock,
        ) {
    final now = _clock();
    for (final seed in seeds) {
      _latest[seed.stock.symbol] = Quote(
        symbol: seed.stock.symbol,
        ltp: seed.previousClose,
        previousClose: seed.previousClose,
        direction: TickDirection.flat,
        timestamp: now,
        sequence: 0,
      );
    }
  }

  final Random _random;
  final DateTime Function() _clock;
  final List<String> _symbols;
  final Map<String, Quote> _latest = {};
  final StreamController<Quote> _controller =
      StreamController<Quote>.broadcast();

  Timer? _timer;
  double _ticksPerSecondPerStock;
  int _sequence = 0;

  Stream<Quote> get ticks => _controller.stream;
  bool get isRunning => _timer != null;
  double get ticksPerSecondPerStock => _ticksPerSecondPerStock;

  set ticksPerSecondPerStock(double value) {
    _ticksPerSecondPerStock = _clamp(value);
    if (isRunning) {
      stop();
      start();
    }
  }

  /// Time between two ticks across the whole feed.
  Duration get tickInterval {
    final perSecond = _ticksPerSecondPerStock * _symbols.length;
    final micros = (Duration.microsecondsPerSecond / perSecond).round();
    return Duration(microseconds: max(micros, 1000));
  }

  Quote latest(String symbol) {
    final quote = _latest[symbol];
    if (quote == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown symbol');
    }
    return quote;
  }

  void start() {
    if (_timer != null || _controller.isClosed) return;
    _timer = Timer.periodic(tickInterval, (_) => emitTick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Produces one tick. Public for deterministic tests.
  @visibleForTesting
  Quote emitTick() {
    final symbol = _symbols[_random.nextInt(_symbols.length)];
    final previous = _latest[symbol]!;
    final ltp = _nextPrice(previous);
    final quote = Quote(
      symbol: symbol,
      ltp: ltp,
      previousClose: previous.previousClose,
      direction: ltp > previous.ltp ? TickDirection.up : TickDirection.down,
      timestamp: _clock(),
      sequence: ++_sequence,
    );
    _latest[symbol] = quote;
    if (!_controller.isClosed) _controller.add(quote);
    return quote;
  }

  Money _nextPrice(Quote quote) {
    const tick = FeedConfig.tickSizePaise;
    final ltp = quote.ltp.paise;
    final close = quote.previousClose.paise;
    // ₹1,000+ stocks move in proportionally bigger steps.
    final scale = max(1, ltp ~/ 100000);
    var steps = (_random.nextInt(3) + 1) * (_random.nextBool() ? 1 : -1);
    // Integer drift check (±4%) — no doubles near money.
    final driftBps = (ltp - close) * 10000 ~/ close;
    if (driftBps > 400) {
      steps = -steps.abs();
    } else if (driftBps < -400) {
      steps = steps.abs();
    }
    return Money.paise(max(tick, ltp + steps * tick * scale));
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }

  static double _clamp(double v) => v
      .clamp(
        FeedConfig.minTicksPerSecondPerStock,
        FeedConfig.maxTicksPerSecondPerStock,
      )
      .toDouble();
}
