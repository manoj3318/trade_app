import 'package:flutter/material.dart';

import 'package:market_pulse/app/app.dart';
import 'package:market_pulse/app/di/app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();
  runApp(MarketPulseApp(dependencies: dependencies));
}
