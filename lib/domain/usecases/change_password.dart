import '../repositories/auth_repository.dart';

class ChangePassword {
  const ChangePassword(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) {
    if (newPassword.length < 6) {
      throw const AuthException('New password must be at least 6 characters');
    }
    return _repository.changePassword(
      userId: userId,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
