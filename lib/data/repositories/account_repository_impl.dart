import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/remote/api_client.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Account _accountFromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as int,
        userId: json['userId'] as int,
        type: AccountType.values.byName(json['type'] as String),
        accountNumber: json['accountNumber'] as String,
        balance: (json['balance'] as num).toDouble(),
      );

  @override
  Future<List<Account>> accountsForUser(int userId) async {
    final data = await _apiClient.get('accounts');
    final accounts = data['accounts'] as List<dynamic>;
    return accounts.map((e) => _accountFromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> transferBetweenAccounts({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
  }) async {
    try {
      await _apiClient.post('transfer', {
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amount': amount,
      });
    } on ApiException catch (e) {
      if (e.statusCode == 422) throw const InsufficientFundsException();
      rethrow;
    }
  }

  @override
  Future<void> debitAccount({
    required int accountId,
    required double amount,
    required String recipientName,
    required String recipientAccountNumber,
    String? note,
  }) async {
    try {
      await _apiClient.post('transferExternal', {
        'fromAccountId': accountId,
        'amount': amount,
        'recipientName': recipientName,
        'recipientAccountNumber': recipientAccountNumber,
        if (note != null) 'note': note,
      });
    } on ApiException catch (e) {
      if (e.statusCode == 422) throw const InsufficientFundsException();
      rethrow;
    }
  }

  @override
  Future<void> creditAccount({required int accountId, required double amount, String? note}) async {
    await _apiClient.post('topUp', {
      'accountId': accountId,
      'amount': amount,
      if (note != null) 'note': note,
    });
  }
}
