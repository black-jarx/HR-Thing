import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../models/department.dart';
import '../providers/hr_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _companyCtrl;
  bool _initialized = false;

  static const _currencies = ['\$', '€', '£', 'د.ع '];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _companyCtrl =
          TextEditingController(text: context.read<HrProvider>().companyName);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    super.dispose();
  }

  Future<void> _addDepartmentDialog(
      BuildContext context, HrProvider hr) async {
    final nameCtrl = TextEditingController();
    final mgrCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Department'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Department Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: mgrCtrl,
              decoration: const InputDecoration(labelText: 'Department Manager'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: budgetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Monthly Budget (${hr.currencySymbol})',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              await hr.addDepartment(
                Department(
                  name: name,
                  manager: mgrCtrl.text.trim(),
                  budget: double.tryParse(budgetCtrl.text.trim()) ?? 0,
                ),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Add'),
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
    final selectedCurrency =
        _currencies.contains(hr.currencySymbol) ? hr.currencySymbol : '\$';

    return SingleChildScrollView(
      padding: EdgeInsets.all(width >= 700 ? 28 : 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Departments & Settings',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 18),

            // General Settings
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('General Preferences',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _companyCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Company Name'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () async {
                            await hr.updateCompanyName(_companyCtrl.text);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Company name saved')),
                              );
                            }
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCurrency,
                            decoration:
                                const InputDecoration(labelText: 'Currency'),
                            items: const [
                              DropdownMenuItem(
                                  value: '\$', child: Text('USD (\$)')),
                              DropdownMenuItem(
                                  value: '€', child: Text('EUR (€)')),
                              DropdownMenuItem(
                                  value: '£', child: Text('GBP (£)')),
                              DropdownMenuItem(
                                  value: 'د.ع ', child: Text('IQD (د.ع)')),
                            ],
                            onChanged: (v) {
                              if (v != null) hr.updateCurrency(v);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Dark Mode'),
                            value: hr.themeMode == ThemeMode.dark,
                            onChanged: (_) => hr.toggleTheme(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Departments
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Departments',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        FilledButton.icon(
                          onPressed: () => _addDepartmentDialog(context, hr),
                          icon: const Icon(Symbols.add, size: 18),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...hr.departments.map((d) {
                      final count = hr.departmentHeadcount[d.name] ?? 0;
                      return Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Symbols.business),
                            title: Text(d.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              'Manager: ${d.manager.isEmpty ? 'Unassigned' : d.manager}  •  $count staff  •  Budget: ${hr.formatMoney(d.budget)}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Delete department',
                              icon: Icon(Symbols.delete,
                                  color: theme.colorScheme.error, size: 19),
                              onPressed: d.id == null
                                  ? null
                                  : () => hr.deleteDepartment(d.id!),
                            ),
                          ),
                          const Divider(),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Local SQLite Database & Export
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Local SQLite Database',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Symbols.folder_open, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SelectableText(
                            hr.databasePath,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final path = await hr.exportEmployeesCsv();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text('Employees CSV saved: $path')),
                              );
                            }
                          },
                          icon: const Icon(Symbols.download, size: 18),
                          label: const Text('Export Employees CSV'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Reset Demo Data?'),
                                content: const Text(
                                  'This clears all current records and restores the sample HR dataset.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Reset'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await hr.resetDemoData();
                            }
                          },
                          icon: const Icon(Symbols.refresh, size: 18),
                          label: const Text('Reset Demo Data'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
