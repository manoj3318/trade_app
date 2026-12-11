/// Integer division rounded half away from zero. Avoids `double` entirely.
int divideRounded(int numerator, int denominator) {
  if (denominator == 0) {
    throw ArgumentError.value(denominator, 'denominator', 'Must not be zero');
  }
  final negative = (numerator < 0) != (denominator < 0);
  final n = numerator.abs();
  final d = denominator.abs();
  final quotient = (2 * n + d) ~/ (2 * d);
  return negative ? -quotient : quotient;
}
