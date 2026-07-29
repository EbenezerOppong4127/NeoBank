import '../entities/account.dart';
import '../repositories/account_repository.dart';

class GetAccounts {
  final AccountRepository repository;
  const GetAccounts(this.repository);

  Future<List<Account>> call(int userId) => repository.accountsForUser(userId);
}
