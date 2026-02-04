import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/dashboard_provider.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key});

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _AdminDashboard(),
      _CustomerManagement(),
      _LoanApproval(),
      _EmiMonitoring(),
      _AdminReports(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('NovaLoan Admin'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: const Icon(Icons.security, size: 20),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (MediaQuery.of(context).size.width > 800)
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  label: Text('Customers'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.fact_check_outlined),
                  label: Text('Approvals'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.payments_outlined),
                  label: Text('EMI'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.analytics_outlined),
                  label: Text('Reports'),
                ),
              ],
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: pages[_index],
            ),
          ),
        ],
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width <= 800
          ? BottomNavigationBar(
              currentIndex: _index,
              onTap: (value) => setState(() => _index = value),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people_outline_rounded),
                  label: 'Customers',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.fact_check_outlined),
                  label: 'Approvals',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.payments_outlined),
                  label: 'EMI',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.analytics_outlined),
                  label: 'Reports',
                ),
              ],
            )
          : null,
    );
  }
}

// ----------------- DASHBOARD -----------------
class _AdminDashboard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // KPI Cards
          FutureBuilder(
            future: Future.wait([
              dashboard.getTotalCustomers(),
              dashboard.getPendingLoans(),
              dashboard.getApprovedLoans(),
              dashboard.getEmiCollected(),
            ]),
            builder: (context, AsyncSnapshot<List<int>> snapshot) {
              if (!snapshot.hasData) return const Text("Loading KPIs...");

              final totalCustomers = snapshot.data![0];
              final pendingLoans = snapshot.data![1];
              final approvedLoans = snapshot.data![2];
              final emiCollected = snapshot.data![3];

              final cards = [
                _KpiCard(label: 'Total customers', value: totalCustomers.toString()),
                _KpiCard(label: 'Loans pending', value: pendingLoans.toString()),
                _KpiCard(label: 'Loans approved', value: approvedLoans.toString()),
                _KpiCard(label: 'EMI collected (MTD)', value: '₹ $emiCollected'),
              ];

              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 800;
                  return isWide
                      ? Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: cards
                              .map((c) => SizedBox(width: (constraints.maxWidth - 36) / 4, child: c))
                              .toList(),
                        )
                      : Column(
                          children: cards
                              .map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c))
                              .toList(),
                        );
                },
              );
            },
          ),

          const SizedBox(height: 24),

          // Charts
          FutureBuilder(
            future: dashboard.getAllLoansWithEmi(),
            builder: (context, AsyncSnapshot<List<Map<String, Object?>>> snapshot) {
              if (!snapshot.hasData) return const Text("Loading charts...");

              final loans = snapshot.data!;
              // Loan growth: number of approved loans per month
              final monthlyCounts = List.generate(6, (_) => 0); // Sep-Feb
              final months = ['Sep', 'Oct', 'Nov', 'Dec', 'Jan', 'Feb'];

              for (var loan in loans) {
                if (loan['status'] == 'approved' && loan['due_date'] != null) {
                  final date = DateTime.tryParse(loan['due_date'].toString());
                  if (date != null) {
                    final index = date.month >= 9
                        ? date.month - 9
                        : date.month + 3; // Sep=0, Oct=1...
                    if (index >= 0 && index < 6) monthlyCounts[index]++;
                  }
                }
              }

              // EMI collection: percentages of paid vs unpaid
              final totalEmi = loans.where((l) => l['emi_amount'] != null).length;
              final paidEmi = loans.where((l) => l['paid'] == 1).length;
              final onTime = totalEmi == 0 ? 0 : (paidEmi * 100 ~/ totalEmi);
              final overdue = totalEmi == 0 ? 0 : 100 - onTime;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Loan growth', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 180,
                              child: BarChart(
                                BarChartData(
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();
                                          if (index < 0 || index >= months.length) return const SizedBox.shrink();
                                          return Text(months[index]);
                                        },
                                      ),
                                    ),
                                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  barGroups: List.generate(
                                    6,
                                    (i) => BarChartGroupData(
                                      x: i,
                                      barRods: [BarChartRodData(toY: monthlyCounts[i].toDouble(), color: AppColors.primary, width: 14)],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('EMI collections', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 180,
                              child: PieChart(
                                PieChartData(
                                  centerSpaceRadius: 40,
                                  sections: [
                                    PieChartSectionData(
                                      value: onTime.toDouble(),
                                      color: AppColors.accentGreen,
                                      title: 'On time $onTime%',
                                      radius: 60,
                                      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                    PieChartSectionData(
                                      value: overdue.toDouble(),
                                      color: AppColors.accentRed,
                                      title: 'Overdue $overdue%',
                                      radius: 60,
                                      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// KPI CARD
class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  const _KpiCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

// ---------------- PLACEHOLDER SCREENS -----------------
class _CustomerManagement extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          showDialog(context: context, builder: (_) => AddCustomerDialog());
        },
        child: const Text("Add Customer"),
      ),
    );
  }
}

class _LoanApproval extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Text("Loan Approval Screen"));
}

class _EmiMonitoring extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Text("EMI Monitoring Screen"));
}

class _AdminReports extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Text("Admin Reports Screen"));
}

// ---------------- ADD CUSTOMER DIALOG -----------------
class AddCustomerDialog extends ConsumerStatefulWidget {
  const AddCustomerDialog({super.key});

  @override
  ConsumerState<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends ConsumerState<AddCustomerDialog> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.read(dashboardProvider);

    return AlertDialog(
      title: const Text("Add Customer"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
          TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
          TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
          TextField(controller: addressController, decoration: const InputDecoration(labelText: "Address")),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () async {
            await dashboard.addCustomer(
              nameController.text,
              emailController.text,
              phoneController.text,
              addressController.text,
            );
            Navigator.pop(context);
          },
          child: const Text("Add"),
        ),
      ],
    );
  }
}
