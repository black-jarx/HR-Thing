import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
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
      BuildContext context, HrProvider hr, AppLocalizations s) async {
    final nameCtrl = TextEditingController();
    final mgrCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.t('add_department')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: s.t('department_name')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: mgrCtrl,
              decoration: InputDecoration(labelText: s.t('department_manager')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: budgetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${s.t('monthly_budget')} (${hr.currencySymbol})',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.t('cancel')),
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
            child: Text(s.t('add')),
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
              s.t('settings_title'),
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
                    Text(
                      s.t('general_preferences'),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _companyCtrl,
                            decoration: InputDecoration(
                                labelText: s.t('company_name')),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () async {
                            await hr.updateCompanyName(_companyCtrl.text);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(s.t('company_name_saved'))),
                              );
                            }
                          },
                          child: Text(s.t('save')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: hr.languageCode,
                            decoration:
                                InputDecoration(labelText: s.t('language')),
                            items: [
                              DropdownMenuItem(
                                value: 'en',
                                child: Text(s.t('lang_en')),
                              ),
                              DropdownMenuItem(
                                value: 'ar',
                                child: Text(s.t('lang_ar')),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) hr.setLanguage(v);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCurrency,
                            decoration:
                                InputDecoration(labelText: s.t('currency')),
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
                            title: Text(s.t('dark_mode')),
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
                        Text(
                          s.t('departments'),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        FilledButton.icon(
                          onPressed: () =>
                              _addDepartmentDialog(context, hr, s),
                          icon: const Icon(Symbols.add, size: 18),
                          label: Text(s.t('add')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (hr.departments.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          s.t('no_departments_yet'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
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
                                '${s.t('manager')}: ${d.manager.isEmpty ? s.t('unassigned') : d.manager}  •  ${hr.formatNumber(count)} ${s.t('staff')}  •  ${s.t('budget')}: ${hr.formatMoney(d.budget)}',
                              ),
                              trailing: IconButton(
                                tooltip: s.t('delete_department'),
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
                    Text(
                      s.t('local_db_title'),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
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
                                  content: Text(
                                      '${s.t('employees_csv_saved')}: $path'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Symbols.download, size: 18),
                          label: Text(s.t('export_employees_csv')),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(s.t('clear_all_data_q')),
                                content: Text(s.t('clear_all_data_msg')),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(s.t('cancel')),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          theme.colorScheme.error,
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(s.t('clear_all_data')),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await hr.clearAllData();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(s.t('data_cleared'))),
                                );
                              }
                            }
                          },
                          icon: Icon(Symbols.delete,
                              size: 18, color: theme.colorScheme.error),
                          label: Text(
                            s.t('clear_all_data'),
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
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
