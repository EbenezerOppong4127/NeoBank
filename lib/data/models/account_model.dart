import '../../domain/entities/account.dart';

class AccountModel extends Account {
  const AccountModel({
    super.id,
    required super.userId,
    required super.type,
    required super.accountNumber,
    required super.balance,
  });

  factory AccountModel.fromMap(Map<String, Object?> map) {
    return AccountModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      type: (map['type'] as String) == 'savings'
          ? AccountType.savings
          : AccountType.checking,
      accountNumber: map['account_number'] as String,
      balance: (map['balance'] as num).toDouble(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'type': type == AccountType.savings ? 'savings' : 'checking',
      'account_number': accountNumber,
      'balance': balance,
    };
  }
}
