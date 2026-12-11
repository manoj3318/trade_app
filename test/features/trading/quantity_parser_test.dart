import 'package:flutter_test/flutter_test.dart';

import 'package:market_pulse/features/trading/domain/validation/order_rejection.dart';
import 'package:market_pulse/features/trading/domain/validation/quantity_parser.dart';

void main() {
  OrderRejection? errorOf(String s) => QuantityParser.parse(s).error;

  test('accepts positive whole numbers', () {
    expect(QuantityParser.parse('10').quantity, 10);
    expect(QuantityParser.parse(' 7 ').quantity, 7);
    expect(QuantityParser.parse('5.0').quantity, 5);
  });

  test('rejects empty, zero, negative and fractional input', () {
    expect(errorOf(''), OrderRejection.emptyQuantity);
    expect(errorOf('0'), OrderRejection.nonPositiveQuantity);
    expect(errorOf('-0'), OrderRejection.nonPositiveQuantity);
    expect(errorOf('-3'), OrderRejection.nonPositiveQuantity);
    expect(errorOf('2.5'), OrderRejection.fractionalQuantity);
    expect(errorOf('0.5'), OrderRejection.fractionalQuantity);
    expect(errorOf('abc'), OrderRejection.invalidQuantity);
    expect(errorOf('1e3'), OrderRejection.invalidQuantity);
  });

  test('rejects absurdly large quantities', () {
    expect(errorOf('100001'), OrderRejection.quantityTooLarge);
    expect(errorOf('99999999999999999999'), OrderRejection.quantityTooLarge);
  });
}
