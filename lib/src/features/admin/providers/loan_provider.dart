import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';

final loansProvider = FutureProvider((ref) {
  return AppDatabase.instance.getLoans();
});

final addLoanProvider = Provider((ref) {
  return (
    int customerId,
    String loanType,
    double amount,
    int tenure,
    double interest,
  ) async {
    await AppDatabase.instance.addLoan({
      'customer_id': customerId,
      'loan_type': loanType,
      'amount': amount,
      'tenure_months': tenure,
      'interest': interest,
      'created_at': DateTime.now().toIso8601String(),
    });
    ref.invalidate(loansProvider);
  };
});
