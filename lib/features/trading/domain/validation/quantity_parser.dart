import 'package:market_pulse/features/trading/domain/validation/order_rejection.dart';

typedef QuantityResult = ({int? quantity, OrderRejection? error});

/// Parses raw text from the quantity field.
///
/// Explicitly rejects (rather than silently fixing) negative, zero and
/// fractional input so the user sees why the order is blocked.
abstract final class QuantityParser {
  static final RegExp _number = RegExp(r'^([+-]?)(\d+)(?:\.(\d*))?$');

  static QuantityResult parse(String raw) {
    final text = raw.trim().replaceAll(',', '');
    if (text.isEmpty) return _fail(OrderRejection.emptyQuantity);
    final match = _number.firstMatch(text);
    if (match == null) return _fail(OrderRejection.invalidQuantity);

    final isNegative = match.group(1) == '-';
    final digits = match.group(2)!;
    final fraction = match.group(3) ?? '';
    final allZero = RegExp(r'^0+$').hasMatch(digits);

    if (isNegative && !(allZero && _isZero(fraction))) {
      return _fail(OrderRejection.nonPositiveQuantity);
    }
    if (!_isZero(fraction)) return _fail(OrderRejection.fractionalQuantity);
    if (allZero) return _fail(OrderRejection.nonPositiveQuantity);

    final value = digits.length > 9 ? null : int.tryParse(digits);
    if (value == null || value > OrderLimits.maxQuantity) {
      return _fail(OrderRejection.quantityTooLarge);
    }
    return (quantity: value, error: null);
  }

  static bool _isZero(String fraction) =>
      fraction.isEmpty || RegExp(r'^0+$').hasMatch(fraction);

  static QuantityResult _fail(OrderRejection e) => (quantity: null, error: e);
}
