import 'package:flutter/material.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/presentation/data_request_labels.dart';

/// Une demande de rectification et sa réponse.
class DataRequestCard extends StatelessWidget {
  const DataRequestCard({
    required this.request,
    this.employeeName,
    this.current,
    this.showCurrent = false,
    this.actions = const <Widget>[],
    super.key,
  });

  final DataRequest request;

  /// Pour la personne qui traite les demandes.
  final String? employeeName;
  final String? current;
  final bool showCurrent;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DataRequest r = request;
    final FileField? field = r.field;
    final TextStyle? muted = context.textStyles.labelLarge?.copyWith(
      color: context.colors.onSurfaceVariant,
      fontWeight: FontWeight.w400,
    );
    final bool late = DateTime.now().isAfter(r.dueAt);
    final (String status, AppTone tone) = r.badge(l10n);
    final DateTime? closedAt = r.closedAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      employeeName ?? r.title(l10n),
                      style: context.textStyles.titleMedium,
                    ),
                    if (employeeName != null) Text(r.title(l10n), style: muted),
                  ],
                ),
              ),
              AppSpacing.gapMd,
              AppBadge(label: status, tone: tone),
            ],
          ),
          if (field != null) ...<Widget>[
            AppSpacing.gapMd,
            if (showCurrent)
              _Value(
                label: l10n.dataCurrentValue,
                value: field.format(context, current) ?? l10n.dataNotSet,
              ),
            _Value(
              label: l10n.dataRequestedValue,
              value: field.format(context, r.value) ?? l10n.dataToClear,
              strong: true,
            ),
          ],
          if (r.message case final String message) ...<Widget>[
            AppSpacing.gapSm,
            Text(
              l10n.hoursQuote(message),
              style: context.textStyles.bodyMedium,
            ),
          ],
          AppSpacing.gapSm,
          if (r.status.isOpen)
            Text(
              late
                  ? l10n.dataAnswerLate(context.formatDate(r.dueAt))
                  : l10n.dataAnswerBefore(context.formatDate(r.dueAt)),
              style: late
                  ? muted?.copyWith(color: context.colors.error)
                  : muted,
            )
          else if (closedAt != null)
            Text(
              // Retirée par la personne elle-même : pas de nom à donner.
              r.handledBy == null || r.status == DataRequestStatus.withdrawn
                  ? context.formatDate(closedAt)
                  : l10n.dataHandledBy(
                      r.handledBy!,
                      context.formatDate(closedAt),
                    ),
              style: muted,
            ),
          if (r.answer case final String answer) ...<Widget>[
            AppSpacing.gapXs,
            Text(l10n.hoursQuote(answer), style: context.textStyles.bodyMedium),
          ],
          if (actions.isNotEmpty) ...<Widget>[AppSpacing.gapMd, ...actions],
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: context.textStyles.bodyMedium?.copyWith(
            fontWeight: strong ? FontWeight.w600 : null,
          ),
        ),
      ],
    ),
  );
}
