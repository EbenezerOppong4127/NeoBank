import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart' show AccountRepository, InsufficientFundsException;
import '../datasources/local/database_helper.dart';
import '../models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  @override
  Future<List<Account>> accountsForUser(int userId) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'accounts',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'type ASC',
    );

    return rows.map(AccountModel.fromMap).toList();
  }

  @override
  Future<void> transferBetweenAccounts({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
  }) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      final fromRows = await txn.query('accounts', where: 'id = ?', whereArgs: [fromAccountId]);
      if (fromRows.isEmpty) throw StateError('Source account not found.');
      final fromBalance = (fromRows.first['balance'] as num).toDouble();
      if (fromBalance < amount) throw const InsufficientFundsException();

      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, fromAccountId],
      );
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance + ? WHERE id = ?',
        [amount, toAccountId],
      );
    });
  }

  @override
  Future<void> debitAccount({required int accountId, required double amount}) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      final rows = await txn.query('accounts', where: 'id = ?', whereArgs: [accountId]);
      if (rows.isEmpty) throw StateError('Account not found.');
      final balance = (rows.first['balance'] as num).toDouble();
      if (balance < amount) throw const InsufficientFundsException();

      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, accountId],
      );
    });
  }

  @override
  Future<void> creditAccount({required int accountId, required double amount}) async {
    final db = await _databaseHelper.database;
    await db.rawUpdate(
      'UPDATE accounts SET balance = balance + ? WHERE id = ?',
      [amount, accountId],
    );
  }
}
