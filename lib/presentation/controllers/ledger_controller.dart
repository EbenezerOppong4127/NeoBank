import 'package:get/get.dart';

import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/get_transactions.dart';

class LedgerController extends GetxController {
  LedgerController({GetTransactions? getTransactions})
      : _getTransactions = getTransactions ?? GetTransactions(TransactionRepositoryImpl());

  final GetTransactions _getTransactions;

  final RxList<Transaction> transactions = <Transaction>[].obs;
  final RxBool isLoading = false.obs;

  Future<void> loadTransactions(int userId) async {
    isLoading.value = true;
    try {
      final result = await _getTransactions(userId);
      transactions.assignAll(result);
    } finally {
      isLoading.value = false;
    }
  }

  void clear() => transactions.clear();
}
