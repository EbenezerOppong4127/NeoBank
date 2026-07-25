import '../entities/account.dart';
import '../entities/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';

class InvalidTransferException implements Exception {
  const InvalidTransferException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Moves money either between the user's own accounts, or out to an
/// external recipient (debit-only, since no other user exists locally).
class TransferFunds {
  const TransferFunds(this._accountRepository, this._transactionRepository);

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;

  Future<void> ownAccounts({
    required int userId,
    required Account from,
    required Account to,
    required double amount,
    String? note,
  }) async {
    _validate(amount);
    if (from.id == null || to.id == null) {
      throw const InvalidTransferException('Account is missing an identifier.');
    }
    if (from.id == to.id) {
      throw const InvalidTransferException('Choose two different accounts.');
    }

    await _accountRepository.transferBetweenAccounts(
      fromAccountId: from.id!,
      toAccountId: to.id!,
      amount: amount,
    );

    final now = DateTime.now();
    await _transactionRepository.record(Transaction(
      userId: userId,
      accountId: from.id!,
      type: TransactionType.transferOut,
      amount: amount,
      note: note,
      counterpartyName: _accountLabel(to.type),
      createdAt: now,
    ));
    await _transactionRepository.record(Transaction(
      userId: userId,
      accountId: to.id!,
      type: TransactionType.transferIn,
      amount: amount,
      note: note,
      counterpartyName: _accountLabel(from.type),
      createdAt: now,
    ));
  }

  Future<void> toExternalRecipient({
    required int userId,
    required Account from,
    required double amount,
    required String recipientName,
    required String recipientAccountNumber,
    String? note,
  }) async {
    _validate(amount);
    if (from.id == null) {
      throw const InvalidTransferException('Account is missing an identifier.');
    }
    if (recipientName.trim().isEmpty) {
      throw const InvalidTransferException('Enter a recipient name.');
    }
    if (recipientAccountNumber.trim().length < 6) {
      throw const InvalidTransferException('Enter a valid recipient account number.');
    }

    await _accountRepository.debitAccount(accountId: from.id!, amount: amount);

    await _transactionRepository.record(Transaction(
      userId: userId,
      accountId: from.id!,
      type: TransactionType.externalTransfer,
      amount: amount,
      note: note,
      counterpartyName: recipientName.trim(),
      counterpartyAccount: recipientAccountNumber.trim(),
      createdAt: DateTime.now(),
    ));
  }

  void _validate(double amount) {
    if (amount <= 0) {
      throw const InvalidTransferException('Enter an amount greater than zero.');
    }
  }

  String _accountLabel(AccountType type) => type == AccountType.savings ? 'Savings' : 'Checking';
}
