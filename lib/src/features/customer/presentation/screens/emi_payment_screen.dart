import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/primary_button.dart';

class EmiPaymentScreen extends StatelessWidget {
  const EmiPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emis = _mockEmis;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          'Upcoming EMIs',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ...emis.map((emi) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _EmiCard(emi: emi),
            )),
      ],
    );
  }
}

class _EmiCard extends StatelessWidget {
  final _Emi emi;

  const _EmiCard({required this.emi});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverdue = emi.status == 'Overdue';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emi.loanName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'EMI #${emi.number} • Due ${emi.dueDate}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  '₹ ${emi.amount.toStringAsFixed(0)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isOverdue
                        ? AppColors.accentRed
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? AppColors.accentRed.withOpacity(0.12)
                        : AppColors.accentAmber.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.fiber_manual_record,
                        size: 10,
                        color: isOverdue
                            ? AppColors.accentRed
                            : AppColors.accentAmber,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        emi.status,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isOverdue
                              ? AppColors.accentRed
                              : AppColors.accentAmber,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  emi.autoPayEnabled ? 'Auto-pay enabled' : 'Tap to enable auto-pay',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Switch(
                  value: emi.autoPayEnabled,
                  onChanged: (_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Auto-pay preferences will sync once backend is connected.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Pay securely',
                    onPressed: () {
                      _showPaymentOptions(context, emi);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentOptions(BuildContext context, _Emi emi) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets +
              const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Text(
                'Pay EMI',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '${emi.loanName} • EMI #${emi.number}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select payment method',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _PaymentMethodTile(
                icon: Icons.qr_code_rounded,
                label: 'UPI',
                description: 'GPay, PhonePe, Paytm and more',
                onTap: () => _showPaymentSuccess(context),
              ),
              _PaymentMethodTile(
                icon: Icons.credit_card_rounded,
                label: 'Debit / Credit Card',
                description: 'Visa, Mastercard, RuPay',
                onTap: () => _showPaymentSuccess(context),
              ),
              _PaymentMethodTile(
                icon: Icons.account_balance_outlined,
                label: 'Net Banking',
                description: 'All major banks supported',
                onTap: () => _showPaymentSuccess(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPaymentSuccess(BuildContext context) {
    Navigator.of(context).pop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets +
              const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_rounded,
                color: AppColors.accentGreen,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'Payment successful',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'We’ve received your EMI payment. A digital receipt has been generated.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Download receipt (PDF)',
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Receipt download will be enabled once backend is wired.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.08),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _Emi {
  final String loanName;
  final int number;
  final String dueDate;
  final double amount;
  final String status;
  final bool autoPayEnabled;

  _Emi({
    required this.loanName,
    required this.number,
    required this.dueDate,
    required this.amount,
    required this.status,
    this.autoPayEnabled = false,
  });
}

final _mockEmis = <_Emi>[
  _Emi(
    loanName: 'Home Loan',
    number: 24,
    dueDate: '05 Feb 2026',
    amount: 18200,
    status: 'Upcoming',
    autoPayEnabled: true,
  ),
  _Emi(
    loanName: 'Auto Loan',
    number: 11,
    dueDate: '02 Feb 2026',
    amount: 14500,
    status: 'Overdue',
  ),
];

