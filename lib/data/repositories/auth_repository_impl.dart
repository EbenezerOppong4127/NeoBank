import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/secure_storage_service.dart';
import '../datasources/remote/api_client.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    ApiClient? apiClient,
    SecureStorageService? secureStorageService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _secureStorageService = secureStorageService ?? SecureStorageService.instance;

  final ApiClient _apiClient;
  final SecureStorageService _secureStorageService;

  User _userFromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
      );

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final data = await _apiClient.post('register', {
        'name': name,
        'email': email,
        'password': password,
      });
      final user = _userFromJson(data['user'] as Map<String, dynamic>);
      final token = data['token'] as String;
      await _secureStorageService.saveSession(token: token, userId: user.id!);
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await _apiClient.post('login', {
        'email': email,
        'password': password,
      });
      final user = _userFromJson(data['user'] as Map<String, dynamic>);
      final token = data['token'] as String;
      await _secureStorageService.saveSession(token: token, userId: user.id!);
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _apiClient.post('logout', {});
    } on ApiException {
      // Ignore network/token errors on logout; clear local session regardless.
    }
    await _secureStorageService.clearSession();
  }

  @override
  Future<User?> currentUser() async {
    final userId = await _secureStorageService.readUserId();
    if (userId == null) return null;

    try {
      final data = await _apiClient.get('currentUser');
      final userJson = data['user'] as Map<String, dynamic>?;
      return userJson == null ? null : _userFromJson(userJson);
    } on ApiException {
      return null;
    }
  }

  @override
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post('changePassword', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }
}
