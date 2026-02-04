class Loan {
  final int? id;
  final String customerName;
  final double amount;
  final double interest;
  final int tenure;
  final String status;

  Loan({
    this.id,
    required this.customerName,
    required this.amount,
    required this.interest,
    required this.tenure,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'amount': amount,
      'interest': interest,
      'tenure': tenure,
      'status': status,
    };
  }

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'],
      customerName: map['customerName'],
      amount: map['amount'],
      interest: map['interest'],
      tenure: map['tenure'],
      status: map['status'],
    );
  }
}
