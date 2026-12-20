import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../models/employee.dart';
import '../models/payroll.dart';
import '../providers/hr_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/kpi_card.dart';
import '../widgets/status_badge.dart';

class PayrollScreen extends StatelessWidget {
  const PayrollScreen({super.key});

  void _shiftMonth(HrProvider hr, int delta) {
    final parts = hr.selectedMonthKey.split('-');
    final year = int.tryParse(parts[0]) ?? DateTime.now().year;
    final month = int.tryParse(parts[1]) ?? DateTime.now().month;
    final next = DateTime(year, month + delta, 1);
    hr.setPayrollMonth(DateFormat('yyyy-MM').format(next));
  }

  Future<void> _editPayroll(
    BuildContext context,
    HrProvider hr,
    Employee emp,
    PayrollRecord rec,
  ) async {
    final bonusCtrl =
        TextEditingController(text: rec.bonus.toStringAsFixed(0));
    final deductCtrl =
        TextEditingController(text: rec.deductions.toStringAsFixed(0));
    final baseCtrl =
        TextEditingController(text: rec.baseSalary.toStringAsFixed(0));
    var status = rec.status;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Payslip — ${emp.fullName} (${rec.monthKey})'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: baseCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Base Salary (${hr.currencySymbol})',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: bonusCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Bonus (${hr.currencySymbol})',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: deductCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Deductions (${hr.currencySymbol})',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const ['Pending', 'Approved', 'Paid']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => status = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () async {
                final updated = rec.copyWith(
                  baseSalary: double.tryParse(baseCtrl.text.trim()) ??
                      rec.baseSalary,
                  bonus: double.tryParse(bonusCtrl.text.trim()) ?? 0,
                  deductions: double.tryParse(deductCtrl.text.trim()) ?? 0,
                  status: status,
                  paidDate: status == 'Paid'
                      ? (rec.paidDate ??
                          DateFormat('yyyy-MM-dd').format(DateTime.now()))
                      : null,
                );
                await hr.savePayrollRecord(updated);
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Symbols.save, size: 18),
              label: const Text('Update Payslip'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportCsv(BuildContext context, HrProvider hr) async {
    final path = await hr.exportPayrollCsv();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payroll CSV exported to: $path')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 880;

    final records = hr.payrollForSelectedMonth;
    final totalNet = records.fold(0.0, (sum, r) => sum + r.netSalary);
    final totalBonus = records.fold(0.0, (sum, r) => sum + r.bonus);
    final totalDeductions = records.fold(0.0, (sum, r) => sum + r.deductions);
    final paidCount = records.where((r) => r.status == 'Paid').length;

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
                    'Payroll & Salaries',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Period: ${hr.selectedMonthKey}  •  $paidCount / ${records.length} paid',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _shiftMonth(hr, -1),
                    icon: const Icon(Symbols.chevron_left, size: 18),
                    label: const Text('Prev'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _shiftMonth(hr, 1),
                    icon: const Icon(Symbols.chevron_right, size: 18),
                    label: const Text('Next'),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        records.isEmpty ? null : () => _exportCsv(context, hr),
                    icon: const Icon(Symbols.download, size: 18),
                    label: const Text('Export CSV'),
                  ),
                  if (records.isEmpty)
                    FilledButton.icon(
                      onPressed: hr.generateMonthlyPayroll,
                      icon: const Icon(Symbols.receipt_long, size: 18),
                      label: const Text('Generate Payroll'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: hr.markAllPayrollPaid,
                      icon: const Icon(Symbols.done_all, size: 18),
                      label: const Text('Mark All Paid'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          GridView.count(
            crossAxisCount: width >= 960
                ? 3
                : width >= 600
                    ? 2
                    : 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: width >= 960 ? 2.1 : 2.6,
            children: [
              KpiCard(
                label: 'Total Net Payroll',
                value: hr.formatMoney(totalNet),
                icon: Symbols.payments,
                color: AppTheme.primarySeed,
              ),
              KpiCard(
                label: 'Total Bonuses',
                value: hr.formatMoney(totalBonus),
                icon: Symbols.trending_up,
                color: AppTheme.successGreen,
              ),
              KpiCard(
                label: 'Total Deductions',
                value: hr.formatMoney(totalDeductions),
                icon: Symbols.receipt_long,
                color: AppTheme.dangerRed,
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (records.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Symbols.payments, size: 42),
                      const SizedBox(height: 10),
                      Text(
                        'No payroll records for ${hr.selectedMonthKey} yet.',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: hr.generateMonthlyPayroll,
                        icon: const Icon(Symbols.add),
                        label: const Text('Generate From Active Employees'),
                      ),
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
                  columns: const [
                    DataColumn(label: Text('Employee')),
                    DataColumn(label: Text('Base'), numeric: true),
                    DataColumn(label: Text('Bonus'), numeric: true),
                    DataColumn(label: Text('Deductions'), numeric: true),
                    DataColumn(label: Text('Net Salary'), numeric: true),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Edit')),
                  ],
                  rows: records.map((rec) {
                    final emp = hr.employeeById(rec.employeeId);
                    if (emp == null) {
                      return const DataRow(cells: [
                        DataCell(Text('Unknown')),
                        DataCell(Text('-')),
                        DataCell(Text('-')),
                        DataCell(Text('-')),
                        DataCell(Text('-')),
                        DataCell(Text('-')),
                        DataCell(Text('-')),
                      ]);
                    }
                    return DataRow(
                      cells: [
                        DataCell(Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(emp.fullName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            Text(emp.department,
                                style: theme.textTheme.bodySmall),
                          ],
                        )),
                        DataCell(Text(hr.formatMoney(rec.baseSalary))),
                        DataCell(Text(
                          '+${hr.formatMoney(rec.bonus)}',
                          style: const TextStyle(color: AppTheme.successGreen),
                        )),
                        DataCell(Text(
                          '-${hr.formatMoney(rec.deductions)}',
                          style: const TextStyle(color: AppTheme.dangerRed),
                        )),
                        DataCell(Text(
                          hr.formatMoney(rec.netSalary),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )),
                        DataCell(StatusBadge(rec.status)),
                        DataCell(IconButton(
                          tooltip: 'Edit payslip',
                          icon: const Icon(Symbols.edit, size: 19),
                          onPressed: () =>
                              _editPayroll(context, hr, emp, rec),
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            )
          else
            Column(
              children: records.map((rec) {
                final emp = hr.employeeById(rec.employeeId);
                if (emp == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      title: Text(emp.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        'Base ${hr.formatMoney(rec.baseSalary)}  •  +${hr.formatMoney(rec.bonus)}  •  -${hr.formatMoney(rec.deductions)}\nNet: ${hr.formatMoney(rec.netSalary)}',
                      ),
                      isThreeLine: true,
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          StatusBadge(rec.status),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => _editPayroll(context, hr, emp, rec),
                            child: Text(
                              'Edit',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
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
