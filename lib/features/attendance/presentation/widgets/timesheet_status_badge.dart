import 'package:flutter/material.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/attendance/domain/attendance_models.dart';

/// Statut d'une déclaration d'heures (libellé + couleur).
class TimesheetStatusBadge extends StatelessWidget {
  const TimesheetStatusBadge({
    required this.status,
    this.cancelled = false,
    super.key,
  });

  TimesheetStatusBadge.entry(TimesheetEntry entry, {Key? key})
    : this(status: entry.status, cancelled: entry.cancelled, key: key);

  final TimesheetStatus status;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (cancelled) {
      return AppBadge(label: l10n.tsStatusCancelled, tone: AppTone.neutral);
    }
    final (String label, AppTone tone) = switch (status) {
      TimesheetStatus.submitted => (l10n.tsStatusSubmitted, AppTone.neutral),
      TimesheetStatus.confirmed => (l10n.tsStatusConfirmed, AppTone.success),
      TimesheetStatus.disputed => (l10n.tsStatusDisputed, AppTone.error),
      TimesheetStatus.correctionRequested => (
        l10n.tsStatusCorrectionRequested,
        AppTone.warning,
      ),
      TimesheetStatus.corrected => (l10n.tsStatusCorrected, AppTone.info),
      TimesheetStatus.closed => (l10n.tsStatusClosed, AppTone.neutral),
    };
    return AppBadge(label: label, tone: tone);
  }
}
