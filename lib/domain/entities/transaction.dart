enum TransactionType { transferOut, transferIn, externalTransfer, topUp }

/// A single ledger entry for an account: an internal transfer leg, an
/// external transfer debit, or a top-up credit.
class Transaction {
  final int? id;
  final int userId;
  final int accountId;
  final TransactionType type;
  final double amount;
  final String? note;
  final String? counterpartyName;
  final String? counterpartyAccount;
  final DateTime createdAt;

  const Transaction({
    this.id,
    required this.userId,
    required this.accountId,
    required this.type,
    required this.amount,
    this.note,
    this.counterpartyName,
    this.counterpartyAccount,
    required this.createdAt,
  });

  bool get isCredit => type == TransactionType.transferIn || type == TransactionType.topUp;
}
