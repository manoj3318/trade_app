import 'package:market_pulse/features/portfolio/domain/entities/account.dart';

abstract interface class AccountRepository {
  /// Current in-memory state (loaded from disk at startup).
  Account get current;

  /// Emits after every successful [save].
  Stream<Account> watch();

  /// Persists first, then publishes. If persistence fails the in-memory
  /// state is left untouched and the error is rethrown.
  Future<void> save(Account account);

  /// Restores the starting balance and clears holdings and orders.
  Future<void> reset();
}
