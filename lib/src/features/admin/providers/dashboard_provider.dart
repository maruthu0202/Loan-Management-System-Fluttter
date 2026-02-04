import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../../core/database/app_database.dart';

final dashboardProvider = Provider<DashboardProvider>((ref) => DashboardProvider());

class DashboardProvider {
  DashboardProvider() {
    sqfliteFfiInit(); // Initialize FFI
  }

  final db = AppDatabase.instance.database;

  // ---------------- Helper ----------------
  int? firstIntValue(List<Map<String, Object?>> result) {
    if (result.isEmpty) return null;
    final value = result.first.values.first;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return null;
  }

  // ---------------- Dashboard Metrics ----------------
  Future<int> getTotalCustomers() async {
    final database = await db;
    final result = await database.rawQuery('SELECT COUNT(*) FROM customers');
    return firstIntValue(result) ?? 0;
  }

  Future<int> getPendingLoans() async {
    final database = await db;
    final result = await database.rawQuery(
        'SELECT COUNT(*) FROM loans WHERE status="pending"');
    return firstIntValue(result) ?? 0;
  }

  Future<int> getApprovedLoans() async {
    final database = await db;
    final result = await database.rawQuery(
        'SELECT COUNT(*) FROM loans WHERE status="approved"');
    return firstIntValue(result) ?? 0;
  }

  Future<int> getEmiCollected() async {
    final database = await db;
    final result = await database.rawQuery(
        'SELECT SUM(amount) FROM emi_payments WHERE paid=1');
    return firstIntValue(result) ?? 0;
  }

  // ---------------- Customer & Loan Management ----------------
  Future<int> addCustomer(
      String name, String email, String phone, String address) async {
    final database = await db;
    return await database.insert('customers', {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
    });
  }

  Future<int> addLoan(int customerId, double amount,
      {String status = 'pending', String? startDate, String? endDate}) async {
    final database = await db;
    return await database.insert('loans', {
      'customer_id': customerId,
      'amount': amount,
      'status': status,
      'start_date': startDate ?? DateTime.now().toIso8601String(),
      'end_date': endDate,
    });
  }

  Future<int> addEmi(int loanId, double amount, String dueDate,
      {int paid = 0}) async {
    final database = await db;
    return await database.insert('emi_payments', {
      'loan_id': loanId,
      'amount': amount,
      'due_date': dueDate,
      'paid': paid,
    });
  }

  Future<List<Map<String, Object?>>> getEmiDueReminders() async {
    final database = await db;
    final today = DateTime.now().toIso8601String();
    return await database.rawQuery(
        'SELECT c.name, c.phone, l.amount, e.due_date FROM emi_payments e '
        'JOIN loans l ON e.loan_id=l.id '
        'JOIN customers c ON l.customer_id=c.id '
        'WHERE e.paid=0 AND e.due_date<=?', [today]);
  }

  // ---------------- Charts ----------------
  Future<Map<String, double>> getLoanGrowthData() async {
    final database = await db;
    final months = ['Sep', 'Oct', 'Nov', 'Dec', 'Jan', 'Feb'];
    Map<String, double> data = {};
    for (var m in months) {
      final result = await database.rawQuery(
          'SELECT SUM(amount) FROM loans WHERE strftime("%m", start_date) = ?',
          [_monthToNumber(m).toString().padLeft(2, '0')]);
      data[m] = firstIntValue(result)?.toDouble() ?? 0;
    }
    return data;
  }

  Future<Map<String, double>> getEmiCollectionData() async {
    final database = await db;

    final onTimeResult =
        await database.rawQuery('SELECT SUM(amount) AS ontime FROM emi_payments WHERE paid=1');
    final ontime = firstIntValue(onTimeResult)?.toDouble() ?? 0;

    final graceResult = await database.rawQuery(
        'SELECT SUM(amount) AS grace FROM emi_payments WHERE paid=0 AND due_date >= date("now")');
    final grace = firstIntValue(graceResult)?.toDouble() ?? 0;

    final overdueResult = await database.rawQuery(
        'SELECT SUM(amount) AS overdue FROM emi_payments WHERE paid=0 AND due_date < date("now")');
    final overdue = firstIntValue(overdueResult)?.toDouble() ?? 0;

    return {'On time': ontime, 'Grace': grace, 'Overdue': overdue};
  }

  int _monthToNumber(String month) {
    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12
    };
    return months[month] ?? 1;
  }

  // ---------------- Reports ----------------
  Future<List<Map<String, Object?>>> getAllLoansWithEmi() async {
    final database = await db;
    return await database.rawQuery('''
      SELECT c.name AS customer, l.amount AS loan_amount, l.status, 
             e.amount AS emi_amount, e.due_date, e.paid
      FROM loans l
      JOIN customers c ON l.customer_id=c.id
      LEFT JOIN emi_payments e ON e.loan_id=l.id
    ''');
  }
}
