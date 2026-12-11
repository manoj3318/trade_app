import 'package:flutter/material.dart';

import 'package:market_pulse/app/di/app_scope.dart';
import 'package:market_pulse/app/theme/app_theme.dart';

/// Available wallet balance, shown in every app bar.
class WalletChip extends StatelessWidget {
  const WalletChip({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ListenableBuilder(
        listenable: account,
        builder: (context, _) => Chip(
          visualDensity: VisualDensity.compact,
          avatar: const Icon(Icons.account_balance_wallet_outlined, size: 16),
          label: Text(
            account.account.balance.format(),
            style: AppText.numeric.merge(Theme.of(context).textTheme.labelMedium),
          ),
        ),
      ),
    );
  }
}
