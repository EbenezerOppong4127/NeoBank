import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> register({
    required String name,
    required String email,
    required String password,
  });

  Future<User> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<User?> currentUser();

  /// Verifies [currentPassword] against the stored hash, then updates it to
  /// [newPassword]. Throws [AuthException] if the current password is wrong.
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  });
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}
