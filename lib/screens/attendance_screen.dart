import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/attendance.dart';
import '../models/employee.dart';
import '../providers/hr_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  static const _statuses = ['Present', 'Remote', 'Late', 'Absent', 'On Leave'];

  Future<void> _pickDate(BuildContext context, HrProvider hr) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: hr.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      await hr.setAttendanceDate(picked);
    }
  }

  Future<void> _editTimes(
    BuildContext context,
    HrProvider hr,
    Employee emp,
    AttendanceRecord? current,
    AppLocalizations s,
  ) async {
    final inCtrl = TextEditingController(text: current?.checkIn ?? '09:00');
    final outCtrl = TextEditingController(text: current?.checkOut ?? '17:00');
    final noteCtrl = TextEditingController(text: current?.note ?? '');
    var selectedStatus = current?.status ?? 'Present';

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('${s.t('log_presence')} — ${emp.fullName}'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: InputDecoration(labelText: s.t('status')),
                  items: _statuses
                      .map((st) => DropdownMenuItem(
                          value: st, child: Text(s.trStatus(st))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedStatus = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: inCtrl,
                        decoration: InputDecoration(
                          labelText: s.t('check_in'),
                          prefixIcon: const Icon(Symbols.login),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: outCtrl,
                        decoration: InputDecoration(
                          labelText: s.t('check_out'),
                          prefixIcon: const Icon(Symbols.logout),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: s.t('note_optional'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.t('cancel')),
            ),
            FilledButton.icon(
              onPressed: () async {
                if (emp.id != null) {
                  await hr.markAttendance(
                    employeeId: emp.id!,
                    status: selectedStatus,
                    checkIn: inCtrl.text.trim(),
                    checkOut: outCtrl.text.trim(),
                    note: noteCtrl.text.trim(),
                  );
                }
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Symbols.save, size: 18),
              label: Text(s.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final activeEmployees =
        hr.employees.where((e) => e.status != 'Terminated').toList();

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
                    s.t('attendance_title'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    hr.formatReadableDate(hr.selectedDate),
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
                    onPressed: () => hr.setAttendanceDate(
                        hr.selectedDate.subtract(const Duration(days: 1))),
                    icon: const Icon(Symbols.chevron_left, size: 18),
                    label: Text(s.t('prev')),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pickDate(context, hr),
                    icon: const Icon(Symbols.calendar_month, size: 18),
                    label: Text(hr.selectedDateKey),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => hr.setAttendanceDate(
                        hr.selectedDate.add(const Duration(days: 1))),
                    icon: const Icon(Symbols.chevron_right, size: 18),
                    label: Text(s.t('next')),
                  ),
                  FilledButton.icon(
                    onPressed:
                        activeEmployees.isEmpty ? null : hr.markAllPresent,
                    icon: const Icon(Symbols.done_all, size: 18),
                    label: Text(s.t('mark_all_present')),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _SummaryChip(
                s.trStatus('Present'),
                hr.attendanceForSelectedDate
                    .where((a) => a.status == 'Present')
                    .length,
                AppTheme.successGreen,
              ),
              _SummaryChip(
                s.trStatus('Remote'),
                hr.remoteCount,
                AppTheme.infoBlue,
              ),
              _SummaryChip(
                s.trStatus('Late'),
                hr.lateCount,
                AppTheme.warningAmber,
              ),
              _SummaryChip(
                s.trStatus('On Leave'),
                hr.onLeaveCount,
                AppTheme.violet,
              ),
              _SummaryChip(
                s.trStatus('Absent'),
                hr.absentCount,
                AppTheme.dangerRed,
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (activeEmployees.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Symbols.event_available, size: 42),
                      const SizedBox(height: 10),
                      Text(s.t('no_active_employees')),
                    ],
                  ),
                ),
              ),
            )
          else
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activeEmployees.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final emp = activeEmployees[index];
                  final rec = emp.id != null
                      ? hr.attendanceForEmployee(emp.id!)
                      : null;
                  final currentStatus = rec?.status ?? 'Unmarked';

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: theme.colorScheme.primary
                                    .withValues(alpha: 0.12),
                                child: Text(
                                  emp.initials,
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      emp.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      rec?.checkIn != null
                                          ? '${s.t('in_label')} ${rec!.checkIn}${rec.checkOut != null ? ' • ${s.t('out_label')} ${rec.checkOut}' : ''}'
                                          : emp.department,
                                      style: theme.textTheme.bodySmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final status in _statuses)
                              ChoiceChip(
                                label: Text(
                                  s.trStatus(status),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                selected: currentStatus == status,
                                selectedColor: StatusBadge.colorFor(status)
                                    .withValues(alpha: 0.2),
                                onSelected: (_) async {
                                  if (emp.id != null) {
                                    await hr.markAttendance(
                                      employeeId: emp.id!,
                                      status: status,
                                    );
                                  }
                                },
                              ),
                            IconButton(
                              tooltip: s.t('edit_times_tooltip'),
                              icon: const Icon(Symbols.schedule, size: 19),
                              onPressed: () =>
                                  _editTimes(context, hr, emp, rec, s),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _SummaryChip(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: $count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
