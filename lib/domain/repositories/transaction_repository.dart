import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> transactionsForUser(int userId);

  Future<int> record(Transaction transaction);
}
