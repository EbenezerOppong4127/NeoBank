import 'package:get/get.dart';

import '../../data/repositories/account_repository_impl.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/get_accounts.dart';
import '../../domain/usecases/top_up_account.dart';
import '../../domain/usecases/transfer_funds.dart';

class AccountController extends GetxController {
  AccountController({
    GetAccounts? getAccounts,
    TransferFunds? transferFunds,
    TopUpAccount? topUpAccount,
  })  : _getAccounts = getAccounts ?? GetAccounts(AccountRepositoryImpl()),
        _transferFunds = transferFunds ??
            TransferFunds(AccountRepositoryImpl(), TransactionRepositoryImpl()),
        _topUpAccount = topUpAccount ??
            TopUpAccount(AccountRepositoryImpl(), TransactionRepositoryImpl());

  final GetAccounts _getAccounts;
  final TransferFunds _transferFunds;
  final TopUpAccount _topUpAccount;

  final RxList<Account> accounts = <Account>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  double get netWorth => accounts.fold(0, (sum, account) => sum + account.balance);

  Account? get checking => _firstOfType(AccountType.checking);

  Account? get savings => _firstOfType(AccountType.savings);

  Account? _firstOfType(AccountType type) {
    for (final account in accounts) {
      if (account.type == type) return account;
    }
    return null;
  }

  Future<void> loadAccounts(int userId) async {
    isLoading.value = true;
    try {
      final result = await _getAccounts(userId);
      accounts.assignAll(result);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> transferBetweenOwnAccounts({
    required int userId,
    required Account from,
    required Account to,
    required double amount,
    String? note,
  }) async {
    isSubmitting.value = true;
    try {
      await _transferFunds.ownAccounts(
        userId: userId,
        from: from,
        to: to,
        amount: amount,
        note: note,
      );
      await loadAccounts(userId);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> transferToExternalRecipient({
    required int userId,
    required Account from,
    required double amount,
    required String recipientName,
    required String recipientAccountNumber,
    String? note,
  }) async {
    isSubmitting.value = true;
    try {
      await _transferFunds.toExternalRecipient(
        userId: userId,
        from: from,
        amount: amount,
        recipientName: recipientName,
        recipientAccountNumber: recipientAccountNumber,
        note: note,
      );
      await loadAccounts(userId);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> topUp({
    required int userId,
    required Account account,
    required double amount,
    String? note,
  }) async {
    isSubmitting.value = true;
    try {
      await _topUpAccount(userId: userId, account: account, amount: amount, note: note);
      await loadAccounts(userId);
    } finally {
      isSubmitting.value = false;
    }
  }

  void clear() => accounts.clear();
}
