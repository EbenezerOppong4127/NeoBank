import '../entities/account.dart';

abstract class AccountRepository {
  Future<List<Account>> accountsForUser(int userId);

  /// Moves [amount] from [fromAccountId] to [toAccountId] atomically and
  /// records the corresponding ledger entries. Throws
  /// [InsufficientFundsException] if the source balance is too low.
  Future<void> transferBetweenAccounts({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
  });

  /// Debits [amount] from [accountId] for an external transfer and records
  /// the ledger entry with the recipient's details. Throws
  /// [InsufficientFundsException] if the balance is too low.
  Future<void> debitAccount({
    required int accountId,
    required double amount,
    required String recipientName,
    required String recipientAccountNumber,
    String? note,
  });

  /// Credits [amount] to [accountId] (e.g. a top-up) and records the ledger
  /// entry.
  Future<void> creditAccount({required int accountId, required double amount, String? note});
}

class InsufficientFundsException implements Exception {
  const InsufficientFundsException();

  @override
  String toString() => 'Insufficient funds for this transaction.';
}
