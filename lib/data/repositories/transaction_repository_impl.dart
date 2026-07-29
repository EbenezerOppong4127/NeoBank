import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  @override
  Future<List<Transaction>> transactionsForUser(int userId) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
    );

    return rows.map(TransactionModel.fromMap).toList();
  }

  @override
  Future<int> record(Transaction transaction) async {
    final db = await _databaseHelper.database;
    final model = TransactionModel(
      userId: transaction.userId,
      accountId: transaction.accountId,
      type: transaction.type,
      amount: transaction.amount,
      note: transaction.note,
      counterpartyName: transaction.counterpartyName,
      counterpartyAccount: transaction.counterpartyAccount,
      createdAt: transaction.createdAt,
    );
    return db.insert('transactions', model.toMap());
  }
}
