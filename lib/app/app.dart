import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_dependencies.dart';
import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/home_shell.dart';
import 'package:market_pulse/app/theme/app_theme.dart';

class MarketPulseApp extends StatelessWidget {
  const MarketPulseApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: dependencies,
      child: MaterialApp(
        title: 'Market Pulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: const HomeShell(),
      ),
    );
  }
}
