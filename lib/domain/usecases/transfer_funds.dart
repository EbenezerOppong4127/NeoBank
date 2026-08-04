import '../entities/account.dart';
import '../repositories/account_repository.dart';

class InvalidTransferException implements Exception {
  const InvalidTransferException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Moves money either between the user's own accounts, or out to an
/// external recipient. The repository is responsible for debiting/crediting
/// and recording the ledger entry atomically.
class TransferFunds {
  const TransferFunds(this._accountRepository);

  final AccountRepository _accountRepository;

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

    await _accountRepository.debitAccount(
      accountId: from.id!,
      amount: amount,
      recipientName: recipientName.trim(),
      recipientAccountNumber: recipientAccountNumber.trim(),
      note: note,
    );
  }

  void _validate(double amount) {
    if (amount <= 0) {
      throw const InvalidTransferException('Enter an amount greater than zero.');
    }
  }
}
