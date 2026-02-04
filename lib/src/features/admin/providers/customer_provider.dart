import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';

final customersProvider = FutureProvider((ref) {
  return AppDatabase.instance.getCustomers();
});

final addCustomerProvider = Provider((ref) {
  return (String name, String email, String phone) async {
    await AppDatabase.instance.addCustomer({
      'name': name,
      'email': email,
      'phone': phone,
      'created_at': DateTime.now().toIso8601String(),
    });
    ref.invalidate(customersProvider);
  };
});
