import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../providers/hr_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/kpi_card.dart';
import '../widgets/mini_bar_chart.dart';
import '../widgets/status_badge.dart';
import 'employee_form_dialog.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 960;
    final crossAxisCount = width >= 1120
        ? 4
        : width >= 620
            ? 2
            : 1;

    final deptColors = [
      AppTheme.primarySeed,
      AppTheme.accentTeal,
      AppTheme.violet,
      AppTheme.warningAmber,
      AppTheme.infoBlue,
    ];

    final deptEntries = hr.departmentHeadcount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final attendanceBars = [
      MiniBarItem(
        label: 'Present (In-office)',
        value: hr.attendanceForSelectedDate
            .where((a) => a.status == 'Present')
            .length
            .toDouble(),
        color: AppTheme.successGreen,
      ),
      MiniBarItem(
        label: 'Remote',
        value: hr.remoteCount.toDouble(),
        color: AppTheme.infoBlue,
      ),
      MiniBarItem(
        label: 'Late Arrival',
        value: hr.lateCount.toDouble(),
        color: AppTheme.warningAmber,
      ),
      MiniBarItem(
        label: 'On Leave',
        value: hr.onLeaveCount.toDouble(),
        color: AppTheme.violet,
      ),
      MiniBarItem(
        label: 'Absent',
        value: hr.absentCount.toDouble(),
        color: AppTheme.dangerRed,
      ),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(width >= 700 ? 28 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overview Dashboard',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat('EEEE, MMM d, yyyy').format(hr.selectedDate)}  •  ${hr.companyName}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => onNavigate(2),
                    icon: const Icon(Symbols.event_available, size: 18),
                    label: const Text('Attendance'),
                  ),
                  FilledButton.icon(
                    onPressed: () => EmployeeFormDialog.show(context),
                    icon: const Icon(Symbols.add, size: 18),
                    label: const Text('Add Employee'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // KPI Grid
          GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: crossAxisCount == 1 ? 2.6 : 1.7,
            children: [
              KpiCard(
                label: 'Total Employees',
                value: hr.totalEmployees.toString(),
                subtitle: '${hr.departments.length} active departments',
                icon: Symbols.group,
                color: AppTheme.primarySeed,
                onTap: () => onNavigate(1),
              ),
              KpiCard(
                label: 'Present Today',
                value: '${hr.presentCount} / ${hr.totalEmployees}',
                subtitle:
                    '${hr.attendanceRate.toStringAsFixed(0)}% attendance rate',
                icon: Symbols.check_circle,
                color: AppTheme.successGreen,
                onTap: () => onNavigate(2),
              ),
              KpiCard(
                label: 'Monthly Payroll',
                value: hr.formatMoney(hr.monthlyPayrollTotal),
                subtitle: 'Period: ${hr.selectedMonthKey}',
                icon: Symbols.account_balance_wallet,
                color: AppTheme.accentTeal,
                onTap: () => onNavigate(3),
              ),
              KpiCard(
                label: 'Pending Leaves',
                value: hr.pendingLeavesCount.toString(),
                subtitle: '${hr.onLeaveCount} away today',
                icon: Symbols.beach_access,
                color: AppTheme.warningAmber,
                onTap: () => onNavigate(4),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Charts row
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Presence Breakdown",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MiniBarChart(items: attendanceBars),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Headcount by Department',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MiniBarChart(
                            items: [
                              for (var i = 0; i < deptEntries.length; i++)
                                MiniBarItem(
                                  label: deptEntries[i].key,
                                  value: deptEntries[i].value.toDouble(),
                                  color: deptColors[i % deptColors.length],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Presence Breakdown",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    MiniBarChart(items: attendanceBars),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Headcount by Department',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    MiniBarChart(
                      items: [
                        for (var i = 0; i < deptEntries.length; i++)
                          MiniBarItem(
                            label: deptEntries[i].key,
                            value: deptEntries[i].value.toDouble(),
                            color: deptColors[i % deptColors.length],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Recent Leave Requests & Quick Actions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Leave Requests',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => onNavigate(4),
                        icon: const Icon(Symbols.chevron_right, size: 18),
                        label: const Text('View all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (hr.leaves.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('No leave requests recorded yet.'),
                    )
                  else
                    ...hr.leaves.take(4).map((leave) {
                      final emp = hr.employeeById(leave.employeeId);
                      return Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              child: Text(
                                emp?.initials ?? '?',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              emp?.fullName ?? 'Unknown Employee',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${leave.type} • ${leave.startDate} to ${leave.endDate} (${leave.days}d)',
                            ),
                            trailing: StatusBadge(leave.status),
                          ),
                          const Divider(),
                        ],
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
