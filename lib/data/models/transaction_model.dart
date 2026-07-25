import '../../domain/entities/transaction.dart';

class TransactionModel extends Transaction {
  const TransactionModel({
    super.id,
    required super.userId,
    required super.accountId,
    required super.type,
    required super.amount,
    super.note,
    super.counterpartyName,
    super.counterpartyAccount,
    required super.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      accountId: map['account_id'] as int,
      type: _typeFromString(map['type'] as String),
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String?,
      counterpartyName: map['counterparty_name'] as String?,
      counterpartyAccount: map['counterparty_account'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'account_id': accountId,
      'type': _typeToString(type),
      'amount': amount,
      'note': note,
      'counterparty_name': counterpartyName,
      'counterparty_account': counterpartyAccount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static TransactionType _typeFromString(String value) {
    return TransactionType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => TransactionType.transferOut,
    );
  }

  static String _typeToString(TransactionType type) => type.name;
}
