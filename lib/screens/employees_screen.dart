import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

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

  void _confirmDelete(BuildContext context, HrProvider hr, Employee emp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Employee?'),
        content: Text(
          'Remove ${emp.fullName} (${emp.code}) along with their attendance, payroll, and leave history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context, HrProvider hr, Employee emp) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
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
              _ProfileRow(Symbols.business, 'Department', emp.department),
              _ProfileRow(Symbols.payments, 'Monthly Salary',
                  hr.formatMoney(emp.baseSalary)),
              _ProfileRow(Symbols.calendar_month, 'Hire Date', emp.hireDate),
              _ProfileRow(Symbols.mail, 'Email', emp.email),
              _ProfileRow(Symbols.call, 'Phone', emp.phone),
              if (emp.notes != null && emp.notes!.isNotEmpty)
                _ProfileRow(Symbols.info, 'Notes', emp.notes!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              EmployeeFormDialog.show(context, employee: emp);
            },
            icon: const Icon(Symbols.edit, size: 18),
            label: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 880;

    final deptOptions = [
      'All',
      ...hr.departments.map((d) => d.name),
    ];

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
                    'Employees Directory',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    '${filtered.length} of ${hr.employees.length} team members',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () => EmployeeFormDialog.show(context),
                icon: const Icon(Symbols.add, size: 18),
                label: const Text('Add Employee'),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Filters bar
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
                      decoration: const InputDecoration(
                        hintText: 'Search name, ID, role, dept...',
                        prefixIcon: Icon(Symbols.search),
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
                          const InputDecoration(labelText: 'Department'),
                      items: deptOptions
                          .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)))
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
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        'All',
                        'Active',
                        'On Leave',
                        'Probation',
                        'Terminated',
                      ]
                          .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)))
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
            const Card(
              child: Padding(
                padding: EdgeInsets.all(36),
                child: Center(
                  child: Text('No matching employees found.'),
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
                  columns: const [
                    DataColumn(label: Text('Employee')),
                    DataColumn(label: Text('Role')),
                    DataColumn(label: Text('Department')),
                    DataColumn(label: Text('Salary'), numeric: true),
                    DataColumn(label: Text('Hire Date')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: filtered.map((emp) {
                    return DataRow(
                      cells: [
                        DataCell(
                          InkWell(
                            onTap: () => _showProfileSheet(context, hr, emp),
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
                                tooltip: 'View profile',
                                icon: const Icon(Symbols.visibility, size: 19),
                                onPressed: () =>
                                    _showProfileSheet(context, hr, emp),
                              ),
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Symbols.edit, size: 19),
                                onPressed: () => EmployeeFormDialog.show(
                                    context,
                                    employee: emp),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: Icon(Symbols.delete,
                                    size: 19, color: theme.colorScheme.error),
                                onPressed: () =>
                                    _confirmDelete(context, hr, emp),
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
                      onTap: () => _showProfileSheet(context, hr, emp),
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
                                  '${emp.code}  •  ${hr.formatMoney(emp.baseSalary)}/mo',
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
                                          _confirmDelete(context, hr, emp),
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
