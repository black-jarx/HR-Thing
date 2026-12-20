import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../models/leave_request.dart';
import '../providers/hr_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class LeavesScreen extends StatefulWidget {
  const LeavesScreen({super.key});

  @override
  State<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends State<LeavesScreen> {
  String _statusFilter = 'All';

  Future<void> _showNewLeaveDialog(BuildContext context, HrProvider hr) async {
    final active = hr.employees.where((e) => e.status != 'Terminated').toList();
    if (active.isEmpty) return;

    var selectedEmpId = active.first.id!;
    var type = 'Annual';
    final startCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final endCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd')
          .format(DateTime.now().add(const Duration(days: 1))),
    );
    final reasonCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New Leave Request'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedEmpId,
                  decoration: const InputDecoration(labelText: 'Employee'),
                  items: active
                      .map((e) => DropdownMenuItem(
                            value: e.id,
                            child: Text(e.fullName),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedEmpId = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Leave Type'),
                  items: const [
                    'Annual',
                    'Sick',
                    'Remote',
                    'Unpaid',
                    'Emergency',
                  ]
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => type = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Start Date'),
                        readOnly: true,
                        onTap: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: DateTime.tryParse(startCtrl.text) ??
                                DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (p != null) {
                            startCtrl.text = DateFormat('yyyy-MM-dd').format(p);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: endCtrl,
                        decoration:
                            const InputDecoration(labelText: 'End Date'),
                        readOnly: true,
                        onTap: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: DateTime.tryParse(endCtrl.text) ??
                                DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (p != null) {
                            endCtrl.text = DateFormat('yyyy-MM-dd').format(p);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Reason'),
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
                final s = DateTime.tryParse(startCtrl.text) ?? DateTime.now();
                final e = DateTime.tryParse(endCtrl.text) ?? s;
                final days = (e.difference(s).inDays.abs()) + 1;
                await hr.addLeave(
                  LeaveRequest(
                    employeeId: selectedEmpId,
                    type: type,
                    startDate: startCtrl.text.trim(),
                    endDate: endCtrl.text.trim(),
                    days: days,
                    reason: reasonCtrl.text.trim(),
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Symbols.save, size: 18),
              label: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;

    final filtered = hr.leaves
        .where((l) => _statusFilter == 'All' || l.status == _statusFilter)
        .toList();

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
                    'Leave Management',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    '${hr.pendingLeavesCount} pending approval',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: () => _showNewLeaveDialog(context, hr),
                icon: const Icon(Symbols.add, size: 18),
                label: const Text('New Request'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['All', 'Pending', 'Approved', 'Rejected']
                .map(
                  (s) => ChoiceChip(
                    label: Text(s),
                    selected: _statusFilter == s,
                    onSelected: (_) => setState(() => _statusFilter = s),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: Text('No leave requests found.')),
              ),
            )
          else
            Column(
              children: filtered.map((leave) {
                final emp = hr.employeeById(leave.employeeId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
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
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    emp?.fullName ?? 'Unknown Employee',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15),
                                  ),
                                  Text(
                                    '${leave.type} • ${leave.startDate} to ${leave.endDate} (${leave.days} days)',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (leave.reason.isNotEmpty)
                                    Text(
                                      leave.reason,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusBadge(leave.status),
                              if (leave.status == 'Pending' &&
                                  leave.id != null) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'Approve',
                                  icon: const Icon(
                                    Symbols.check_circle,
                                    color: AppTheme.successGreen,
                                  ),
                                  onPressed: () => hr.updateLeaveStatus(
                                      leave.id!, 'Approved'),
                                ),
                                IconButton(
                                  tooltip: 'Reject',
                                  icon: const Icon(
                                    Symbols.cancel,
                                    color: AppTheme.dangerRed,
                                  ),
                                  onPressed: () => hr.updateLeaveStatus(
                                      leave.id!, 'Rejected'),
                                ),
                              ],
                              if (leave.id != null)
                                IconButton(
                                  tooltip: 'Delete request',
                                  icon: const Icon(Symbols.delete, size: 19),
                                  onPressed: () => hr.deleteLeave(leave.id!),
                                ),
                            ],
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
