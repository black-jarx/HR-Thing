import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/employee.dart';
import '../providers/hr_provider.dart';
import '../widgets/status_badge.dart';
import 'employee_form_dialog.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  String _query = '';
  String _deptFilter = 'All';
  String _statusFilter = 'All';

  void _confirmDelete(
      BuildContext context, HrProvider hr, Employee emp, AppLocalizations s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.t('delete_employee_q')),
        content: Text(
          '${emp.fullName} (${emp.code})\n${s.t('delete_employee_msg')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.pop(context);
              if (emp.id != null) {
                await hr.deleteEmployee(emp.id!);
              }
            },
            child: Text(s.t('delete')),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(
      BuildContext context, HrProvider hr, Employee emp, AppLocalizations s) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor:
                  theme.colorScheme.primary.withValues(alpha: 0.14),
              child: Text(
                emp.initials,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(emp.fullName, style: theme.textTheme.titleMedium),
                  Text(
                    '${emp.code} • ${emp.role}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusBadge(emp.status),
              const SizedBox(height: 16),
              _ProfileRow(Symbols.business, s.t('department'), emp.department),
              _ProfileRow(Symbols.payments, s.t('monthly_salary'),
                  hr.formatMoney(emp.baseSalary)),
              _ProfileRow(
                  Symbols.calendar_month, s.t('hire_date'), emp.hireDate),
              _ProfileRow(Symbols.mail, s.t('email'), emp.email),
              _ProfileRow(Symbols.call, s.t('phone'), emp.phone),
              if (emp.notes != null && emp.notes!.isNotEmpty)
                _ProfileRow(Symbols.info, s.t('notes'), emp.notes!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.t('close')),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              EmployeeFormDialog.show(context, employee: emp);
            },
            icon: const Icon(Symbols.edit, size: 18),
            label: Text(s.t('edit')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 880;

    final deptSet = <String>{
      ...hr.departments.map((d) => d.name),
      ...hr.employees.map((e) => e.department),
    };
    final deptOptions = ['All', ...deptSet];

    final filtered = hr.employees.where((e) {
      final matchesQuery = _query.isEmpty ||
          e.fullName.toLowerCase().contains(_query) ||
          e.code.toLowerCase().contains(_query) ||
          e.role.toLowerCase().contains(_query) ||
          e.department.toLowerCase().contains(_query);
      final matchesDept = _deptFilter == 'All' || e.department == _deptFilter;
      final matchesStatus =
          _statusFilter == 'All' || e.status == _statusFilter;
      return matchesQuery && matchesDept && matchesStatus;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(width >= 700 ? 28 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('employees_title'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    '${hr.formatNumber(filtered.length)} ${s.t('team_members_of')} ${hr.formatNumber(hr.employees.length)} ${s.t('team_members')}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () => EmployeeFormDialog.show(context),
                icon: const Icon(Symbols.add, size: 18),
                label: Text(s.t('add_employee')),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 220,
                      maxWidth: 340,
                    ),
                    child: TextField(
                      onChanged: (v) =>
                          setState(() => _query = v.trim().toLowerCase()),
                      decoration: InputDecoration(
                        hintText: s.t('search_employees'),
                        prefixIcon: const Icon(Symbols.search),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      initialValue: deptOptions.contains(_deptFilter)
                          ? _deptFilter
                          : 'All',
                      decoration:
                          InputDecoration(labelText: s.t('department')),
                      items: deptOptions
                          .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(d == 'All' ? s.t('all') : d)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _deptFilter = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 165,
                    child: DropdownButtonFormField<String>(
                      initialValue: _statusFilter,
                      decoration: InputDecoration(labelText: s.t('status')),
                      items: const [
                        'All',
                        'Active',
                        'On Leave',
                        'Probation',
                        'Terminated',
                      ]
                          .map((st) => DropdownMenuItem(
                              value: st, child: Text(s.trStatus(st))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _statusFilter = v);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Symbols.group, size: 42),
                      const SizedBox(height: 10),
                      Text(
                        hr.employees.isEmpty
                            ? s.t('no_employees_found')
                            : s.t('no_matching_employees'),
                        textAlign: TextAlign.center,
                      ),
                      if (hr.employees.isEmpty) ...[
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => EmployeeFormDialog.show(context),
                          icon: const Icon(Symbols.add, size: 18),
                          label: Text(s.t('add_employee')),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else if (isDesktop)
            Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStatePropertyAll(
                    theme.colorScheme.surfaceContainerLow,
                  ),
                  columns: [
                    DataColumn(label: Text(s.t('employee'))),
                    DataColumn(label: Text(s.t('role'))),
                    DataColumn(label: Text(s.t('department'))),
                    DataColumn(label: Text(s.t('salary')), numeric: true),
                    DataColumn(label: Text(s.t('hire_date'))),
                    DataColumn(label: Text(s.t('status'))),
                    DataColumn(label: Text(s.t('actions'))),
                  ],
                  rows: filtered.map((emp) {
                    return DataRow(
                      cells: [
                        DataCell(
                          InkWell(
                            onTap: () =>
                                _showProfileSheet(context, hr, emp, s),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  child: Text(
                                    emp.initials,
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(emp.fullName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(emp.code,
                                        style: theme.textTheme.bodySmall),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        DataCell(Text(emp.role)),
                        DataCell(Text(emp.department)),
                        DataCell(Text(
                          hr.formatMoney(emp.baseSalary),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(emp.hireDate)),
                        DataCell(StatusBadge(emp.status)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: s.t('view_profile'),
                                icon: const Icon(Symbols.visibility, size: 19),
                                onPressed: () =>
                                    _showProfileSheet(context, hr, emp, s),
                              ),
                              IconButton(
                                tooltip: s.t('edit'),
                                icon: const Icon(Symbols.edit, size: 19),
                                onPressed: () => EmployeeFormDialog.show(
                                    context,
                                    employee: emp),
                              ),
                              IconButton(
                                tooltip: s.t('delete'),
                                icon: Icon(Symbols.delete,
                                    size: 19, color: theme.colorScheme.error),
                                onPressed: () =>
                                    _confirmDelete(context, hr, emp, s),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            )
          else
            Column(
              children: filtered.map((emp) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _showProfileSheet(context, hr, emp, s),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  child: Text(
                                    emp.initials,
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(emp.fullName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15)),
                                      Text('${emp.role} • ${emp.department}',
                                          style: theme.textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                StatusBadge(emp.status),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${emp.code}  •  ${hr.formatMoney(emp.baseSalary)}${s.t('per_month')}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Symbols.edit, size: 19),
                                      onPressed: () => EmployeeFormDialog.show(
                                          context,
                                          employee: emp),
                                    ),
                                    IconButton(
                                      icon: Icon(Symbols.delete,
                                          size: 19,
                                          color: theme.colorScheme.error),
                                      onPressed: () =>
                                          _confirmDelete(context, hr, emp, s),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
