import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/employee.dart';
import '../providers/hr_provider.dart';

class EmployeeFormDialog extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormDialog({super.key, this.employee});

  static Future<void> show(BuildContext context, {Employee? employee}) {
    return showDialog(
      context: context,
      builder: (_) => EmployeeFormDialog(employee: employee),
    );
  }

  @override
  State<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _salaryCtrl;
  late final TextEditingController _hireDateCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _deptCtrl;

  late String _status;

  static const _statuses = ['Active', 'On Leave', 'Probation', 'Terminated'];

  @override
  void initState() {
    super.initState();
    final hr = context.read<HrProvider>();
    final e = widget.employee;

    _codeCtrl = TextEditingController(
      text: e?.code ?? hr.generateNextEmployeeCode(),
    );
    _nameCtrl = TextEditingController(text: e?.fullName ?? '');
    _emailCtrl = TextEditingController(text: e?.email ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _roleCtrl = TextEditingController(text: e?.role ?? '');
    _salaryCtrl = TextEditingController(
      text: e != null ? e.baseSalary.toStringAsFixed(0) : '',
    );
    _hireDateCtrl = TextEditingController(
      text: e?.hireDate ??
          DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now()),
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');

    final deptNames = hr.departments.map((d) => d.name).toList();
    _deptCtrl = TextEditingController(
      text: e?.department ?? (deptNames.isNotEmpty ? deptNames.first : ''),
    );
    _status = e?.status ?? 'Active';
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _roleCtrl.dispose();
    _salaryCtrl.dispose();
    _hireDateCtrl.dispose();
    _notesCtrl.dispose();
    _deptCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickHireDate() async {
    final initial = DateTime.tryParse(_hireDateCtrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      _hireDateCtrl.text = DateFormat('yyyy-MM-dd', 'en_US').format(picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final hr = context.read<HrProvider>();
    final emp = Employee(
      id: widget.employee?.id,
      code: _codeCtrl.text.trim(),
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      role: _roleCtrl.text.trim(),
      department: _deptCtrl.text.trim().isEmpty
          ? 'General'
          : _deptCtrl.text.trim(),
      baseSalary: double.tryParse(_salaryCtrl.text.trim()) ?? 0,
      hireDate: _hireDateCtrl.text.trim(),
      status: _status,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    if (widget.employee == null) {
      await hr.addEmployee(emp);
    } else {
      await hr.updateEmployee(emp);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final s = AppLocalizations.of(context);
    final deptNames = hr.departments.map((d) => d.name).toSet();
    if (_deptCtrl.text.isNotEmpty) {
      deptNames.add(_deptCtrl.text);
    }

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            widget.employee == null ? Symbols.person_add : Symbols.edit,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Text(
            widget.employee == null
                ? s.t('add_employee')
                : s.t('edit_employee'),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _codeCtrl,
                        decoration:
                            InputDecoration(labelText: s.t('employee_id')),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? s.t('required')
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _status,
                        decoration: InputDecoration(labelText: s.t('status')),
                        items: _statuses
                            .map((st) => DropdownMenuItem(
                                value: st, child: Text(s.trStatus(st))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(labelText: s.t('full_name')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? s.t('required')
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _roleCtrl,
                        decoration:
                            InputDecoration(labelText: s.t('job_title')),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? s.t('required')
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: deptNames.isEmpty
                          ? TextFormField(
                              controller: _deptCtrl,
                              decoration: InputDecoration(
                                  labelText: s.t('department')),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? s.t('required')
                                  : null,
                            )
                          : DropdownButtonFormField<String>(
                              initialValue: deptNames.contains(_deptCtrl.text)
                                  ? _deptCtrl.text
                                  : deptNames.first,
                              decoration: InputDecoration(
                                  labelText: s.t('department')),
                              items: deptNames
                                  .map((d) => DropdownMenuItem(
                                      value: d, child: Text(d)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _deptCtrl.text = v);
                                }
                              },
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _salaryCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText:
                              '${s.t('monthly_salary')} (${hr.currencySymbol})',
                        ),
                        validator: (v) {
                          final parsed = double.tryParse(v ?? '');
                          if (parsed == null || parsed < 0) {
                            return s.t('enter_valid_amount');
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _hireDateCtrl,
                        readOnly: true,
                        onTap: _pickHireDate,
                        decoration: InputDecoration(
                          labelText: s.t('hire_date'),
                          suffixIcon: const Icon(Symbols.calendar_month),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: InputDecoration(labelText: s.t('email_address')),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration: InputDecoration(labelText: s.t('phone_number')),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration:
                      InputDecoration(labelText: s.t('notes_optional')),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.t('cancel')),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Symbols.save, size: 18),
          label: Text(
            widget.employee == null ? s.t('save_employee') : s.t('update'),
          ),
        ),
      ],
    );
  }
}
