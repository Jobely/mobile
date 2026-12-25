import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_card.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/payroll/domain/contribution.dart';
import 'package:jobely/features/payroll/presentation/contribution_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/contribution_providers.dart';
import 'package:jobely/features/payroll/presentation/widgets/end_contribution_sheet.dart';
import 'package:jobely/features/session/presentation/permission_gate.dart';

/// Cotisations de l'entreprise : règles actuelles, prochaines et passées.
class ContributionsPage extends ConsumerWidget {
  const ContributionsPage({super.key});

  Future<void> _end(
    BuildContext context,
    WidgetRef ref,
    Contribution item,
  ) async {
    final DateTime? from = await showEndContributionSheet(context, item);
    if (from == null || !context.mounted) return;
    final ContributionController controller = ref.read(
      contributionControllerProvider.notifier,
    );
    await runWithPassword(
      context,
      action: () => controller.end(item.id, from),
      failure: () => controller.failure,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(contributionControllerProvider);
    final bool canEdit = ref.can(AppPermissions.payrollValidate);
    return AppAsyncView<Contributions>(
      value: ref.watch(contributionsProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(contributionsProvider),
      builder: (BuildContext context, Contributions data) {
        final DateTime now = DateTime.now();
        final List<Contribution> stopped = <Contribution>[
          for (final Contribution c in data.items)
            if (c.isStoppedAt(now)) c,
        ];
        final List<Contribution> active = <Contribution>[
          for (final Contribution c in data.items)
            if (!c.isStoppedAt(now)) c,
        ];
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.payMonthPath),
          title: l10n.contributionsTitle,
          bottom: canEdit
              ? AppButton(
                  variant: active.isEmpty
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  label: l10n.contributionAdd,
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(AppRoutes.newContributionPath),
                )
              : null,
          children: <Widget>[
            AppBanner(message: l10n.contributionsNote),
            AppSpacing.gapLg,
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
              AppSpacing.gapLg,
            ],
            if (active.isEmpty)
              AppEmptyState(
                title: l10n.contributionsEmpty,
                message: l10n.contributionsEmptyHint,
              ),
            for (final Contribution c in active) ...<Widget>[
              _ContributionCard(
                item: c,
                currency: data.currency,
                onChange: canEdit && c.endedFrom == null
                    ? () => context.push(
                        AppRoutes.changeContributionLocation(c.id),
                      )
                    : null,
                onEnd: canEdit && c.endedFrom == null && !action.isLoading
                    ? () => _end(context, ref, c)
                    : null,
              ),
              AppSpacing.gapMd,
            ],
            if (stopped.isNotEmpty) ...<Widget>[
              AppSpacing.gapMd,
              AppSectionHeader(title: l10n.contributionsStopped),
              for (final Contribution c in stopped) ...<Widget>[
                _ContributionCard(item: c, currency: data.currency),
                AppSpacing.gapMd,
              ],
            ],
          ],
        );
      },
    );
  }
}

class _ContributionCard extends StatefulWidget {
  const _ContributionCard({
    required this.item,
    required this.currency,
    this.onChange,
    this.onEnd,
  });

  final Contribution item;
  final String currency;
  final VoidCallback? onChange;
  final VoidCallback? onEnd;

  @override
  State<_ContributionCard> createState() => _ContributionCardState();
}

class _ContributionCardState extends State<_ContributionCard> {
  bool _history = false;

  String _rules(ContributionVersion v) =>
      v.shares(context, widget.currency).join(' · ');

  String get _when {
    final l10n = context.l10n;
    final Contribution c = widget.item;
    if (c.neverApplied) return l10n.compensationCancelled;
    final DateTime? end = c.endedFrom;
    if (end != null) {
      return l10n.contributionStoppedFrom(context.formatMonthYear(end));
    }
    return c.current == null
        ? l10n.contributionFrom(context.formatMonthYear(c.shown.from))
        : l10n.contributionSince(context.formatMonthYear(c.current!.from));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Contribution c = widget.item;
    final ContributionVersion shown = c.shown;
    final ContributionVersion? next = c.current == null ? null : c.next;
    final TextStyle? quiet = context.textStyles.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(shown.name, style: context.textStyles.titleLarge),
            AppSpacing.gapXs,
            for (final String s in shown.shares(context, widget.currency))
              Text(s, style: context.textStyles.titleMedium),
            AppSpacing.gapXs,
            Text(_when, style: quiet),
            for (final String s in shown.scope(context)) Text(s, style: quiet),
            if (next != null) ...<Widget>[
              AppSpacing.gapMd,
              AppBanner(
                message:
                    '${l10n.contributionFrom(context.formatMonthYear(next.from))}'
                    '\n${_rules(next)}',
              ),
            ],
            if (widget.onChange != null || widget.onEnd != null) ...<Widget>[
              AppSpacing.gapSm,
              Wrap(
                spacing: AppSpacing.sm,
                children: <Widget>[
                  if (widget.onChange != null)
                    TextButton(
                      onPressed: widget.onChange,
                      child: Text(l10n.contributionChange),
                    ),
                  if (widget.onEnd != null)
                    TextButton(
                      onPressed: widget.onEnd,
                      child: Text(l10n.compensationEnd),
                    ),
                ],
              ),
            ],
            if (c.history.length > 1) ...<Widget>[
              TextButton(
                onPressed: () => setState(() => _history = !_history),
                child: Text(
                  _history
                      ? l10n.compensationHideHistory
                      : l10n.compensationHistory(c.history.length),
                ),
              ),
              if (_history)
                for (final ContributionVersion v in c.history) ...<Widget>[
                  const Divider(height: AppSpacing.xl),
                  Text(
                    <String>[
                      if (v.name != shown.name) v.name,
                      _rules(v),
                    ].join('\n'),
                    style: context.textStyles.bodyMedium,
                  ),
                  for (final String s in v.scope(context))
                    Text(s, style: quiet),
                  Text(
                    <String>[
                      l10n.contributionFrom(context.formatMonthYear(v.from)),
                      ?v.by,
                    ].join(' · '),
                    style: quiet,
                  ),
                ],
            ],
          ],
        ),
      ),
    );
  }
}
