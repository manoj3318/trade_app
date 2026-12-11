import 'dart:math';

/// Generates short unique ids for watchlists and orders.
class IdGenerator {
  IdGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;
  int _counter = 0;

  String next() {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final noise = _random.nextInt(1 << 30).toRadixString(36);
    return '$time-${(_counter++).toRadixString(36)}-$noise';
  }
}
