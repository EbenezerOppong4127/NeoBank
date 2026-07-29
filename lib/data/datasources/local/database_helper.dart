import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/utils/password_hasher.dart';

/// Manages the local SQLite database: schema creation and connection lifecycle.
/// Sprint 1 scope: users and accounts tables.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Demo credentials seeded on first run so the app can be tried without
  /// registering first. Email/password are intentionally simple test values.
  static const String seedEmail = 'demo@neobank.test';
  static const String seedPassword = 'Test1234';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'neobank.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        account_number TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await _createTransactionsTable(db);

    await _seedDemoUser(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createTransactionsTable(db);
    }
  }

  Future<void> _createTransactionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        account_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        note TEXT,
        counterparty_name TEXT,
        counterparty_account TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (account_id) REFERENCES accounts (id)
      )
    ''');
  }

  Future<void> _seedDemoUser(Database db) async {
    final userId = await db.insert('users', {
      'name': 'Demo User',
      'email': seedEmail,
      'password_hash': PasswordHasher.hash(seedPassword),
    });

    await db.insert('accounts', {
      'user_id': userId,
      'type': 'checking',
      'account_number': '400128340091',
      'balance': 2450.75,
    });

    await db.insert('accounts', {
      'user_id': userId,
      'type': 'savings',
      'account_number': '400128340092',
      'balance': 10800.00,
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
