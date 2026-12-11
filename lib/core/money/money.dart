import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/decimal_math.dart';

/// An exact amount of Indian Rupees, stored as an integer number of paise.
///
/// Prices, balances and P&L never pass through `double`, so arithmetic such as
/// `0.10 + 0.20` is exactly `0.30` and quantity × price has no drift.
@immutable
final class Money implements Comparable<Money> {
  const Money.paise(this.paise);

  /// Parses a rupee string such as `"2450.05"`, `"-12"` or `"0.5"`.
  ///
  /// Throws [FormatException] for anything with more than 2 decimals.
  factory Money.parse(String input) {
    final match = _pattern.firstMatch(input.trim());
    if (match == null) {
      throw FormatException('Invalid rupee amount', input);
    }
    final isNegative = match.group(1) != null;
    final rupees = int.parse(match.group(2)!);
    final fraction = int.parse((match.group(3) ?? '').padRight(2, '0'));
    final value = rupees * 100 + fraction;
    return Money.paise(isNegative ? -value : value);
  }

  static const Money zero = Money.paise(0);
  static final RegExp _pattern = RegExp(r'^(-)?(\d+)(?:\.(\d{1,2}))?$');

  final int paise;

  bool get isZero => paise == 0;
  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;
  Money abs() => Money.paise(paise.abs());

  Money operator +(Money other) => Money.paise(paise + other.paise);
  Money operator -(Money other) => Money.paise(paise - other.paise);
  Money operator -() => Money.paise(-paise);

  /// Multiplies by a whole quantity (e.g. shares). Exact.
  Money operator *(int quantity) => Money.paise(paise * quantity);

  /// Divides by a whole quantity, rounding half away from zero to the paisa.
  Money divideBy(int divisor) => Money.paise(divideRounded(paise, divisor));

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  /// `₹1,23,456.78`, using Indian digit grouping.
  String format({bool showPlusSign = false, bool withSymbol = true}) {
    final absolute = paise.abs();
    final rupees = groupIndian(absolute ~/ 100);
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    final sign = paise < 0 ? '-' : (showPlusSign && paise > 0 ? '+' : '');
    return '$sign${withSymbol ? '₹' : ''}$rupees.$fraction';
  }

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => format();
}

/// Formats a whole number with Indian grouping: 1234567 -> 12,34,567.
String groupIndian(int value) {
  final digits = value.abs().toString();
  final sign = value < 0 ? '-' : '';
  if (digits.length <= 3) return '$sign$digits';
  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '$sign${groups.join(',')},$lastThree';
}
