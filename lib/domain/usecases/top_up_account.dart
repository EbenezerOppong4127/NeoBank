import '../entities/account.dart';
import '../repositories/account_repository.dart';
import 'transfer_funds.dart' show InvalidTransferException;

class TopUpAccount {
  const TopUpAccount(this._accountRepository);

  final AccountRepository _accountRepository;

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

    await _accountRepository.creditAccount(accountId: account.id!, amount: amount, note: note);
  }
}
