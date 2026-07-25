import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../../core/utils/password_hasher.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/database_helper.dart';
import '../datasources/local/secure_storage_service.dart';
import '../models/account_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    DatabaseHelper? databaseHelper,
    SecureStorageService? secureStorageService,
  })  : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
        _secureStorageService = secureStorageService ?? SecureStorageService.instance;

  final DatabaseHelper _databaseHelper;
  final SecureStorageService _secureStorageService;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await _databaseHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw AuthException('An account with this email already exists');
    }

    final userModel = UserModel(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: PasswordHasher.hash(password),
    );

    final userId = await db.insert(
      'users',
      userModel.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    await _seedDefaultAccounts(db, userId);

    final token = _generateToken();
    await _secureStorageService.saveSession(token: token, userId: userId);

    return UserModel(
      id: userId,
      name: userModel.name,
      email: userModel.email,
      passwordHash: userModel.passwordHash,
    );
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final db = await _databaseHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw AuthException('No account found for this email');
    }

    final user = UserModel.fromMap(rows.first);
    if (!PasswordHasher.verify(password, user.passwordHash)) {
      throw AuthException('Incorrect password');
    }

    final token = _generateToken();
    await _secureStorageService.saveSession(token: token, userId: user.id!);

    return user;
  }

  @override
  Future<void> logout() => _secureStorageService.clearSession();

  @override
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final db = await _databaseHelper.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId], limit: 1);
    if (rows.isEmpty) {
      throw const AuthException('Account not found');
    }

    final user = UserModel.fromMap(rows.first);
    if (!PasswordHasher.verify(currentPassword, user.passwordHash)) {
      throw const AuthException('Current password is incorrect');
    }

    await db.update(
      'users',
      {'password_hash': PasswordHasher.hash(newPassword)},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  @override
  Future<User?> currentUser() async {
    final userId = await _secureStorageService.readUserId();
    if (userId == null) return null;

    final db = await _databaseHelper.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId], limit: 1);
    if (rows.isEmpty) return null;

    return UserModel.fromMap(rows.first);
  }

  Future<void> _seedDefaultAccounts(Database db, int userId) async {
    final checking = AccountModel(
      userId: userId,
      type: AccountType.checking,
      accountNumber: _generateAccountNumber(),
      balance: 0,
    );
    final savings = AccountModel(
      userId: userId,
      type: AccountType.savings,
      accountNumber: _generateAccountNumber(),
      balance: 0,
    );

    await db.insert('accounts', checking.toMap());
    await db.insert('accounts', savings.toMap());
  }

  String _generateAccountNumber() {
    final random = Random.secure();
    return List.generate(12, (_) => random.nextInt(10)).join();
  }

  String _generateToken() {
    final random = Random.secure();
    return List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  }
}
