import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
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
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/payroll/domain/compensation.dart';
import 'package:jobely/features/payroll/presentation/compensation_labels.dart';
import 'package:jobely/features/payroll/presentation/providers/compensation_providers.dart';
import 'package:jobely/features/payroll/presentation/widgets/end_compensation_sheet.dart';

/// Rémunérations d'une personne : montants, prochains changements, historique.
class MemberCompensationPage extends ConsumerWidget {
  const MemberCompensationPage({required this.employeeId, super.key});

  final String employeeId;

  Future<void> _end(
    BuildContext context,
    WidgetRef ref,
    Compensation item,
  ) async {
    final EndChoice? choice = await showEndCompensationSheet(context, item);
    if (choice == null || !context.mounted) return;
    final CompensationController controller = ref.read(
      compensationControllerProvider.notifier,
    );
    await runWithPassword(
      context,
      action: () => controller.end(employeeId, item.id, choice.endedOn),
      failure: () => controller.failure,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(compensationControllerProvider);
    return AppAsyncView<MemberCompensation>(
      value: ref.watch(memberCompensationProvider(employeeId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(memberCompensationProvider(employeeId)),
      builder: (BuildContext context, MemberCompensation data) {
        final List<Compensation> active = <Compensation>[
          for (final Compensation c in data.items)
            if (c.endedOn == null) c,
        ];
        final List<Compensation> ended = <Compensation>[
          for (final Compensation c in data.items)
            if (c.endedOn != null) c,
        ];
        return AppFormPage(
          onBack: () => context.popOrGo(AppRoutes.compensationsPath),
          title: l10n.employeeCompensation,
          subtitle: data.name,
          bottom: data.canEdit
              ? AppButton(
                  variant: active.isEmpty
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  label: l10n.compensationAdd,
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(
                    AppRoutes.newCompensationLocation(employeeId),
                  ),
                )
              : null,
          children: <Widget>[
            if (!data.canEdit) ...<Widget>[
              AppBanner(message: l10n.compensationOwn),
              AppSpacing.gapLg,
            ],
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
              AppSpacing.gapLg,
            ],
            if (active.isEmpty)
              AppEmptyState(
                title: l10n.compensationEmpty,
                message: data.canEdit ? l10n.compensationEmptyHint : null,
              ),
            for (final Compensation c in active) ...<Widget>[
              _CompensationCard(
                item: c,
                onChange: data.canEdit && c.type != CompensationType.volunteer
                    ? () => context.push(
                        AppRoutes.changeCompensationLocation(employeeId, c.id),
                      )
                    : null,
                onEnd: data.canEdit && !action.isLoading
                    ? () => _end(context, ref, c)
                    : null,
              ),
              AppSpacing.gapMd,
            ],
            if (ended.isNotEmpty) ...<Widget>[
              AppSpacing.gapMd,
              AppSectionHeader(title: l10n.compensationEnded),
              for (final Compensation c in ended) ...<Widget>[
                _CompensationCard(item: c),
                AppSpacing.gapMd,
              ],
            ],
            AppSpacing.gapSm,
            AppFootnote(l10n.compensationNote),
          ],
        );
      },
    );
  }
}

class _CompensationCard extends StatefulWidget {
  const _CompensationCard({required this.item, this.onChange, this.onEnd});

  final Compensation item;
  final VoidCallback? onChange;
  final VoidCallback? onEnd;

  @override
  State<_CompensationCard> createState() => _CompensationCardState();
}

class _CompensationCardState extends State<_CompensationCard> {
  bool _history = false;

  String _amount(CompensationVersion v) => v.amount == null
      ? widget.item.type.label(context.l10n)
      : widget.item.type.withUnit(context.l10n, context.formatMoney(v.amount!));

  String get _when {
    final l10n = context.l10n;
    final Compensation c = widget.item;
    if (c.neverApplied) return l10n.compensationCancelled;
    if (c.endedOn != null) {
      return l10n.compensationEndedOn(context.formatDate(c.endedOn!));
    }
    return c.current == null
        ? l10n.compensationFrom(context.formatDate(c.startsOn))
        : l10n.compensationSince(context.formatDate(c.current!.effectiveFrom));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Compensation c = widget.item;
    final CompensationVersion? next = c.current == null ? null : c.next;
    final CompensationVersion shown = c.current ?? c.next ?? c.history.first;
    final TextStyle? quiet = context.textStyles.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (shown.amount != null)
              Text(
                c.label ?? c.type.label(l10n),
                style: context.textStyles.titleMedium,
              ),
            if (shown.amount != null) AppSpacing.gapXs,
            Text(_amount(shown), style: context.textStyles.titleLarge),
            if (shown.amount == null && c.label != null)
              Text(c.label!, style: context.textStyles.bodyMedium),
            AppSpacing.gapXs,
            Text(_when, style: quiet),
            if (shown.reason != null) Text(shown.reason!, style: quiet),
            if (next != null) ...<Widget>[
              AppSpacing.gapMd,
              AppBanner(
                message: l10n.compensationNext(
                  _amount(next),
                  context.formatDate(next.effectiveFrom),
                ),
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
                      child: Text(l10n.compensationChange),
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
                for (final CompensationVersion v in c.history) ...<Widget>[
                  const Divider(height: AppSpacing.xl),
                  Text(_amount(v), style: context.textStyles.bodyMedium),
                  Text(
                    <String>[
                      l10n.compensationFrom(
                        context.formatDate(v.effectiveFrom),
                      ),
                      ?v.by,
                      ?v.reason,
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
