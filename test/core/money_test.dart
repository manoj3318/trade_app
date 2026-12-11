import 'package:flutter_test/flutter_test.dart';

import 'package:market_pulse/core/money/decimal_math.dart';
import 'package:market_pulse/core/money/money.dart';
import 'package:market_pulse/core/money/percent.dart';

void main() {
  group('Money', () {
    test('parses rupee strings exactly', () {
      expect(Money.parse('2450.05').paise, 245005);
      expect(Money.parse('0.5').paise, 50);
      expect(Money.parse('-12').paise, -1200);
      expect(() => Money.parse('1.005'), throwsFormatException);
      expect(() => Money.parse('abc'), throwsFormatException);
    });

    test('has no floating point drift', () {
      // 0.1 + 0.2 != 0.3 with doubles.
      expect(Money.parse('0.10') + Money.parse('0.20'), Money.parse('0.30'));
      var sum = Money.zero;
      for (var i = 0; i < 1000; i++) {
        sum += Money.parse('0.10');
      }
      expect(sum, Money.parse('100.00'));
      expect(Money.parse('1452.35') * 7, Money.parse('10166.45'));
    });

    test('formats with Indian grouping', () {
      expect(Money.parse('100000000').format(), '₹10,00,00,000.00');
      expect(Money.parse('1234567.8').format(), '₹12,34,567.80');
      expect(Money.parse('999').format(), '₹999.00');
      expect(Money.parse('-1500.5').format(), '-₹1,500.50');
      expect(Money.parse('3.2').format(showPlusSign: true), '+₹3.20');
    });

    test('divides with half-up rounding', () {
      expect(Money.parse('10').divideBy(3), Money.parse('3.33'));
      expect(Money.paise(5).divideBy(2), const Money.paise(3));
      expect(divideRounded(-5, 2), -3);
    });
  });

  group('Percent', () {
    test('computes basis points from integers', () {
      expect(Percent.ratio(1, 3).format(), '+33.33%');
      expect(Percent.ratio(-250, 10000).format(), '-2.50%');
      expect(Percent.ratio(5, 0), Percent.zero);
    });
  });
}
