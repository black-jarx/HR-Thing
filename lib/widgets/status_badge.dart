import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;

  const StatusBadge(this.label, {super.key});

  static Color colorFor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
      case 'active':
      case 'approved':
      case 'paid':
        return AppTheme.successGreen;
      case 'remote':
      case 'annual':
        return AppTheme.infoBlue;
      case 'late':
      case 'pending':
      case 'probation':
      case 'on leave':
        return AppTheme.warningAmber;
      case 'absent':
      case 'rejected':
      case 'terminated':
      case 'emergency':
        return AppTheme.dangerRed;
      case 'sick':
      case 'unpaid':
        return AppTheme.violet;
      default:
        return AppTheme.accentTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final color = colorFor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        s.trStatus(label),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
