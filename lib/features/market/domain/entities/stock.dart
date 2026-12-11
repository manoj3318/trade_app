import 'package:flutter/foundation.dart';

@immutable
class Stock {
  const Stock({required this.symbol, required this.name});

  final String symbol;
  final String name;

  @override
  bool operator ==(Object other) => other is Stock && other.symbol == symbol;

  @override
  int get hashCode => symbol.hashCode;
}
