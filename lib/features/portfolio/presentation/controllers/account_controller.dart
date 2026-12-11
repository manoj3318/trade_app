import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:market_pulse/features/portfolio/domain/entities/account.dart';
import 'package:market_pulse/features/portfolio/domain/repositories/account_repository.dart';

/// Exposes the persisted [Account] to widgets as a [ChangeNotifier].
class AccountController extends ChangeNotifier {
  AccountController(this._repository) : _account = _repository.current {
    _subscription = _repository.watch().listen((account) {
      _account = account;
      notifyListeners();
    });
  }

  final AccountRepository _repository;
  late final StreamSubscription<Account> _subscription;
  Account _account;

  Account get account => _account;

  Future<void> reset() => _repository.reset();

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
