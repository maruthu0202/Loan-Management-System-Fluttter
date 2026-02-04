import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Required for Linux / Windows / macOS
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, 'lms_app.db');

    print('📦 Database Path: \$path');

    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE loans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerName TEXT NOT NULL,
        amount REAL NOT NULL,
        interest REAL NOT NULL,
        tenure INTEGER NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        loanId INTEGER,
        paidAmount REAL,
        paidDate TEXT,
        FOREIGN KEY (loanId) REFERENCES loans(id)
      )
    ''');

    print('✅ Database tables created');
  }

  // ---------------- INSERT ----------------
  Future<int> insertLoan(Map<String, dynamic> loan) async {
    final db = await database;
    return await db.insert('loans', loan);
  }

  // ---------------- READ ----------------
  Future<List<Map<String, dynamic>>> getAllLoans() async {
    final db = await database;
    return await db.query('loans', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getLoanById(int id) async {
    final db = await database;
    final result =
        await db.query('loans', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  // ---------------- UPDATE ----------------
  Future<int> updateLoanStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      'loans',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------- DELETE ----------------
  Future<int> deleteLoan(int id) async {
    final db = await database;
    return await db.delete('loans', where: 'id = ?', whereArgs: [id]);
  }
}
