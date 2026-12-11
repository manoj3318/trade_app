import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/money/decimal_math.dart';

/// A percentage held as basis points (1 bp = 0.01%), computed with integers.
@immutable
final class Percent implements Comparable<Percent> {
  const Percent.basisPoints(this.basisPoints);

  /// `numerator / denominator` as a percentage, rounded to 0.01%.
  /// Returns zero when the denominator is zero (e.g. nothing invested).
  factory Percent.ratio(int numerator, int denominator) {
    if (denominator == 0) return zero;
    return Percent.basisPoints(divideRounded(numerator * 10000, denominator));
  }

  static const Percent zero = Percent.basisPoints(0);

  final int basisPoints;

  bool get isNegative => basisPoints < 0;

  String format({bool showPlusSign = true}) {
    final absolute = basisPoints.abs();
    final whole = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    final sign =
        basisPoints < 0 ? '-' : (showPlusSign && basisPoints > 0 ? '+' : '');
    return '$sign$whole.$fraction%';
  }

  @override
  int compareTo(Percent other) => basisPoints.compareTo(other.basisPoints);

  @override
  bool operator ==(Object other) =>
      other is Percent && other.basisPoints == basisPoints;

  @override
  int get hashCode => basisPoints.hashCode;

  @override
  String toString() => format();
}
