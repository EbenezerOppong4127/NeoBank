import '../entities/account.dart';
import '../entities/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import 'transfer_funds.dart' show InvalidTransferException;

class TopUpAccount {
  const TopUpAccount(this._accountRepository, this._transactionRepository);

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;

  Future<void> call({
    required int userId,
    required Account account,
    required double amount,
    String? note,
  }) async {
    if (amount <= 0) {
      throw const InvalidTransferException('Enter an amount greater than zero.');
    }
    if (account.id == null) {
      throw const InvalidTransferException('Account is missing an identifier.');
    }

    await _accountRepository.creditAccount(accountId: account.id!, amount: amount);

    await _transactionRepository.record(Transaction(
      userId: userId,
      accountId: account.id!,
      type: TransactionType.topUp,
      amount: amount,
      note: note,
      createdAt: DateTime.now(),
    ));
  }
}
