import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/remote/api_client.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Transaction _transactionFromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as int,
        userId: json['userId'] as int,
        accountId: json['accountId'] as int,
        type: TransactionType.values.byName(json['type'] as String),
        amount: (json['amount'] as num).toDouble(),
        note: json['note'] as String?,
        counterpartyName: json['counterpartyName'] as String?,
        counterpartyAccount: json['counterpartyAccount'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  Future<List<Transaction>> transactionsForUser(int userId) async {
    final data = await _apiClient.get('transactions');
    final transactions = data['transactions'] as List<dynamic>;
    return transactions.map((e) => _transactionFromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<int> record(Transaction transaction) {
    throw UnsupportedError(
      'Ledger entries are recorded server-side by AccountRepositoryImpl operations.',
    );
  }
}
