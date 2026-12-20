import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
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
    final s = AppLocalizations.of(context);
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
        label: s.t('present_in_office'),
        value: hr.attendanceForSelectedDate
            .where((a) => a.status == 'Present')
            .length
            .toDouble(),
        color: AppTheme.successGreen,
      ),
      MiniBarItem(
        label: s.t('status_remote'),
        value: hr.remoteCount.toDouble(),
        color: AppTheme.infoBlue,
      ),
      MiniBarItem(
        label: s.t('late_arrival'),
        value: hr.lateCount.toDouble(),
        color: AppTheme.warningAmber,
      ),
      MiniBarItem(
        label: s.t('status_on_leave'),
        value: hr.onLeaveCount.toDouble(),
        color: AppTheme.violet,
      ),
      MiniBarItem(
        label: s.t('status_absent'),
        value: hr.absentCount.toDouble(),
        color: AppTheme.dangerRed,
      ),
    ];

    final presenceCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.t('presence_breakdown'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            MiniBarChart(items: attendanceBars),
          ],
        ),
      ),
    );

    final deptCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.t('headcount_by_dept'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (deptEntries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  s.t('no_departments_yet'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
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
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(width >= 700 ? 28 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                    s.t('dashboard_title'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${hr.formatReadableDate(hr.selectedDate)}  •  ${hr.companyName}',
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
                    label: Text(s.t('nav_attendance')),
                  ),
                  FilledButton.icon(
                    onPressed: () => EmployeeFormDialog.show(context),
                    icon: const Icon(Symbols.add, size: 18),
                    label: Text(s.t('add_employee')),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: crossAxisCount == 1 ? 2.6 : 1.7,
            children: [
              KpiCard(
                label: s.t('total_employees'),
                value: hr.formatNumber(hr.totalEmployees),
                subtitle:
                    '${hr.formatNumber(hr.departments.length)} ${s.t('active_departments')}',
                icon: Symbols.group,
                color: AppTheme.primarySeed,
                onTap: () => onNavigate(1),
              ),
              KpiCard(
                label: s.t('present_today'),
                value:
                    '${hr.formatNumber(hr.presentCount)} / ${hr.formatNumber(hr.totalEmployees)}',
                subtitle:
                    '${hr.attendanceRate.toStringAsFixed(0)}% ${s.t('attendance_rate')}',
                icon: Symbols.check_circle,
                color: AppTheme.successGreen,
                onTap: () => onNavigate(2),
              ),
              KpiCard(
                label: s.t('monthly_payroll'),
                value: hr.formatMoney(hr.monthlyPayrollTotal),
                subtitle: '${s.t('period')}: ${hr.selectedMonthKey}',
                icon: Symbols.account_balance_wallet,
                color: AppTheme.accentTeal,
                onTap: () => onNavigate(3),
              ),
              KpiCard(
                label: s.t('pending_leaves'),
                value: hr.formatNumber(hr.pendingLeavesCount),
                subtitle:
                    '${hr.formatNumber(hr.onLeaveCount)} ${s.t('away_today')}',
                icon: Symbols.beach_access,
                color: AppTheme.warningAmber,
                onTap: () => onNavigate(4),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: presenceCard),
                const SizedBox(width: 16),
                Expanded(child: deptCard),
              ],
            )
          else ...[
            presenceCard,
            const SizedBox(height: 16),
            deptCard,
          ],
          const SizedBox(height: 20),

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
                        s.t('recent_leave_requests'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => onNavigate(4),
                        icon: const Icon(Symbols.chevron_right, size: 18),
                        label: Text(s.t('view_all')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (hr.leaves.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        s.t('no_leave_requests'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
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
                              emp?.fullName ?? s.t('unknown_employee'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${s.trLeaveType(leave.type)} • ${leave.startDate} ${s.t('to')} ${leave.endDate} (${leave.days}${s.t('days_short')})',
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
