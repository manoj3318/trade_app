import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:market_pulse/core/storage/key_value_store.dart';
import 'package:market_pulse/features/portfolio/data/models/account_codec.dart';
import 'package:market_pulse/features/portfolio/domain/entities/account.dart';
import 'package:market_pulse/features/portfolio/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(
    this._store, {
    required bool Function(String symbol) isKnownSymbol,
  }) : _current = _load(_store, isKnownSymbol);

  static const String storageKey = 'account.v1';

  final KeyValueStore _store;
  final StreamController<Account> _changes =
      StreamController<Account>.broadcast();
  Account _current;

  @override
  Account get current => _current;

  @override
  Stream<Account> watch() => _changes.stream;

  @override
  Future<void> save(Account account) async {
    await _store.write(storageKey, jsonEncode(AccountCodec.toJson(account)));
    _current = account;
    _changes.add(account);
  }

  @override
  Future<void> reset() => save(Account.initial());

  static Account _load(
    KeyValueStore store,
    bool Function(String symbol) isKnownSymbol,
  ) {
    final raw = store.read(storageKey);
    if (raw == null) return Account.initial();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Account root is not an object');
      }
      return AccountCodec.fromJson(decoded, isKnownSymbol: isKnownSymbol);
    } on Object catch (error) {
      // Corrupt data should never crash the app; start fresh and log.
      debugPrint('Discarding unreadable account data: $error');
      return Account.initial();
    }
  }
}
