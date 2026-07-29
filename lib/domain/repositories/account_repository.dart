import '../entities/account.dart';

abstract class AccountRepository {
  Future<List<Account>> accountsForUser(int userId);

  /// Moves [amount] from [fromAccountId] to [toAccountId] atomically.
  /// Throws [InsufficientFundsException] if the source balance is too low.
  Future<void> transferBetweenAccounts({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
  });

  /// Debits [amount] from [accountId] for an external transfer. Throws
  /// [InsufficientFundsException] if the balance is too low.
  Future<void> debitAccount({required int accountId, required double amount});

  /// Credits [amount] to [accountId] (e.g. a top-up).
  Future<void> creditAccount({required int accountId, required double amount});
}

class InsufficientFundsException implements Exception {
  const InsufficientFundsException();

  @override
  String toString() => 'Insufficient funds for this transaction.';
}
