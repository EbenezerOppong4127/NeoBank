enum AccountType { checking, savings }

class Account {
  final int? id;
  final int userId;
  final AccountType type;
  final String accountNumber;
  final double balance;

  const Account({
    this.id,
    required this.userId,
    required this.type,
    required this.accountNumber,
    required this.balance,
  });
}
