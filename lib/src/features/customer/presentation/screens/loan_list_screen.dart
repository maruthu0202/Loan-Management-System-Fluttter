import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class LoanListScreen extends StatelessWidget {
  const LoanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loans = _mockLoans;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _LoanCard(loan: loan),
        );
      },
    );
  }
}

class _LoanCard extends StatelessWidget {
  final _Loan loan;

  const _LoanCard({required this.loan});

  Color _statusColor() {
    switch (loan.status) {
      case 'Approved':
        return AppColors.accentGreen;
      case 'Pending':
        return AppColors.accentAmber;
      case 'Rejected':
        return AppColors.accentRed;
      default:
        return AppColors.accentAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          '${loan.type} • ${loan.id}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fiber_manual_record,
                      size: 10,
                      color: _statusColor(),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      loan.status,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _statusColor(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₹ ${loan.principal.toStringAsFixed(0)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _InfoColumn(
                label: 'Tenure',
                value: '${loan.tenureMonths} months',
              ),
              _InfoColumn(
                label: 'Rate',
                value: '${loan.interestRate.toStringAsFixed(1)}%',
              ),
              _InfoColumn(
                label: 'EMI',
                value: '₹ ${loan.emiAmount.toStringAsFixed(0)}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Next EMI: ${loan.nextEmiDate}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (context) {
                      return _LoanDetailsSheet(loan: loan);
                    },
                  );
                },
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('View details'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;

  const _InfoColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LoanDetailsSheet extends StatelessWidget {
  final _Loan loan;

  const _LoanDetailsSheet({required this.loan});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: MediaQuery.of(context).viewInsets +
          const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Text(
              'Loan details',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${loan.type} • ${loan.id}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoColumn(
                  label: 'Principal',
                  value: '₹ ${loan.principal.toStringAsFixed(0)}',
                ),
                _InfoColumn(
                  label: 'Interest rate',
                  value: '${loan.interestRate.toStringAsFixed(2)}%',
                ),
                _InfoColumn(
                  label: 'Tenure',
                  value: '${loan.tenureMonths} months',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'EMI schedule',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withOpacity(0.5),
                ),
              ),
              child: Column(
                children: loan.emiSchedule.map((emi) {
                  return ListTile(
                    dense: true,
                    visualDensity:
                        const VisualDensity(horizontal: 0, vertical: -2),
                    title: Text(
                      emi.label,
                      style: theme.textTheme.bodyMedium,
                    ),
                    subtitle: Text(
                      emi.date,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: Text(
                      '₹ ${emi.amount.toStringAsFixed(0)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: emi.isOverdue
                            ? AppColors.accentRed
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'PDF agreement download will be wired to backend.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Download loan agreement (PDF)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Loan {
  final String id;
  final String type;
  final String status;
  final double principal;
  final double interestRate;
  final int tenureMonths;
  final double emiAmount;
  final String nextEmiDate;
  final List<_Emi> emiSchedule;

  _Loan({
    required this.id,
    required this.type,
    required this.status,
    required this.principal,
    required this.interestRate,
    required this.tenureMonths,
    required this.emiAmount,
    required this.nextEmiDate,
    required this.emiSchedule,
  });
}

class _Emi {
  final String label;
  final String date;
  final double amount;
  final bool isOverdue;

  _Emi({
    required this.label,
    required this.date,
    required this.amount,
    this.isOverdue = false,
  });
}

final _mockLoans = <_Loan>[
  _Loan(
    id: '#HL-48293',
    type: 'Home Loan',
    status: 'Approved',
    principal: 3200000,
    interestRate: 8.2,
    tenureMonths: 240,
    emiAmount: 18200,
    nextEmiDate: '05 Feb 2026',
    emiSchedule: [
      _Emi(label: 'EMI 22', date: '05 Dec 2025', amount: 18200),
      _Emi(label: 'EMI 23', date: '05 Jan 2026', amount: 18200),
      _Emi(label: 'EMI 24', date: '05 Feb 2026', amount: 18200),
    ],
  ),
  _Loan(
    id: '#PL-10923',
    type: 'Personal Loan',
    status: 'Pending',
    principal: 450000,
    interestRate: 13.5,
    tenureMonths: 36,
    emiAmount: 14800,
    nextEmiDate: 'Awaiting approval',
    emiSchedule: [
      _Emi(label: 'EMI 1', date: 'TBD', amount: 14800),
    ],
  ),
  _Loan(
    id: '#AL-85211',
    type: 'Auto Loan',
    status: 'Rejected',
    principal: 950000,
    interestRate: 9.9,
    tenureMonths: 60,
    emiAmount: 20500,
    nextEmiDate: '-',
    emiSchedule: [
      _Emi(label: 'N/A', date: '-', amount: 0),
    ],
  ),
];

