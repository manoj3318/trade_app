import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/features/portfolio/domain/entities/account.dart';
import 'package:market_pulse/features/portfolio/domain/entities/holding.dart';
import 'package:market_pulse/features/portfolio/domain/entities/trade_order.dart';

/// JSON mapping for [Account]. Money is stored as integer paise.
abstract final class AccountCodec {
  static const int version = 1;

  static Map<String, Object?> toJson(Account a) => {
        'version': version,
        'balancePaise': a.balance.paise,
        'holdings': [
          for (final h in a.holdings.values)
            {
              'symbol': h.symbol,
              'quantity': h.quantity,
              'investedPaise': h.invested.paise,
            },
        ],
        'orders': [
          for (final o in a.orders)
            {
              'id': o.id,
              'symbol': o.symbol,
              'side': o.side.name,
              'quantity': o.quantity,
              'pricePaise': o.price.paise,
              'executedAt': o.executedAt.toIso8601String(),
              if (o.realizedPnl != null)
                'realizedPnlPaise': o.realizedPnl!.paise,
            },
        ],
      };

  /// Throws [FormatException] on malformed data. Holdings in symbols that
  /// are no longer tradable (or with no quantity) are skipped.
  static Account fromJson(
    Map<String, Object?> json, {
    required bool Function(String symbol) isKnownSymbol,
  }) {
    final holdings = <String, Holding>{};
    for (final raw in _list(json['holdings'])) {
      final m = _map(raw);
      final symbol = _string(m['symbol']);
      final quantity = _int(m['quantity']);
      if (quantity <= 0 || !isKnownSymbol(symbol)) continue;
      holdings[symbol] = Holding(
        symbol: symbol,
        quantity: quantity,
        invested: Money.paise(_int(m['investedPaise'])),
      );
    }
    final orders = <TradeOrder>[
      for (final raw in _list(json['orders']))
        () {
          final m = _map(raw);
          final pnl = m['realizedPnlPaise'];
          return TradeOrder(
            id: _string(m['id']),
            symbol: _string(m['symbol']),
            side: OrderSide.values.byName(_string(m['side'])),
            quantity: _int(m['quantity']),
            price: Money.paise(_int(m['pricePaise'])),
            executedAt: DateTime.parse(_string(m['executedAt'])),
            realizedPnl: pnl == null ? null : Money.paise(_int(pnl)),
          );
        }(),
    ];
    return Account(
      balance: Money.paise(_int(json['balancePaise'])),
      holdings: holdings,
      orders: orders,
    );
  }

  static List<Object?> _list(Object? v) =>
      v is List<Object?> ? v : throw const FormatException('Expected list');
  static Map<String, Object?> _map(Object? v) => v is Map<String, Object?>
      ? v
      : throw const FormatException('Expected object');
  static String _string(Object? v) =>
      v is String ? v : throw const FormatException('Expected string');
  static int _int(Object? v) =>
      v is int ? v : throw const FormatException('Expected integer');
}
