import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_loader.dart';
import 'package:jobely/core/widgets/app_picker_fields.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_summary_card.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/team/domain/team_models.dart';
import 'package:jobely/features/team/presentation/providers/team_providers.dart';

/// Départ d'un collaborateur : ses effets, calculés par le serveur, avant de
/// confirmer. Rien n'est supprimé.
class DeparturePage extends ConsumerStatefulWidget {
  const DeparturePage({required this.employeeId, super.key});

  final String employeeId;

  @override
  ConsumerState<DeparturePage> createState() => _DeparturePageState();
}

class _DeparturePageState extends ConsumerState<DeparturePage> {
  DateTime? _date;

  void _leave() =>
      context.popOrGo(AppRoutes.employeeLocation(widget.employeeId));

  Future<void> _confirm(EmployeeFile e) async {
    final l10n = context.l10n;
    final bool ok = await AppDialog.confirm(
      context,
      title: l10n.departureConfirmTitle(e.name),
      message: l10n.departureConfirmMessage,
      confirmLabel: l10n.departureAction,
      isDestructive: true,
    );
    if (!ok) return;
    final bool done = await ref
        .read(memberStatusControllerProvider.notifier)
        .recordDeparture(e.id, _date);
    if (done && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<void> action = ref.watch(memberStatusControllerProvider);
    final DepartureQuery query = (id: widget.employeeId, leftOn: _date);
    final AsyncValue<Departure> preview = ref.watch(departureProvider(query));
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    return AppAsyncView<EmployeeFile>(
      value: ref.watch(employeeFileProvider(widget.employeeId)),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(employeeFileProvider(widget.employeeId)),
      builder: (BuildContext context, EmployeeFile e) {
        final DateTime? arrival = e.arrivalDate;
        final bool started = arrival == null || !arrival.isAfter(today);
        return AppFormPage(
          onBack: _leave,
          title: l10n.departureTitle,
          subtitle: e.name,
          bottom: AppButton(
            variant: AppButtonVariant.destructive,
            label: l10n.departureAction,
            isLoading: action.isLoading,
            onPressed: preview.hasValue ? () => _confirm(e) : null,
          ),
          children: <Widget>[
            if (started) ...<Widget>[
              AppDateField(
                label: l10n.departureDate,
                value: _date ?? preview.value?.leftOn ?? today,
                enabled: !action.isLoading,
                firstDate: arrival ?? DateTime(today.year - 5),
                lastDate: today,
                onChanged: (DateTime d) => setState(() => _date = d),
              ),
              AppSpacing.gapLg,
            ],
            ...preview.when(
              loading: () => const <Widget>[AppLoader()],
              error: (Object error, StackTrace _) => <Widget>[
                AppBanner(
                  tone: AppTone.error,
                  message: errorMessage(error, l10n),
                ),
              ],
              data: (Departure d) => <Widget>[
                if (d.pendingRequests > 0) ...<Widget>[
                  AppBanner(
                    tone: AppTone.warning,
                    message: l10n.departurePending(d.pendingRequests),
                  ),
                  AppSpacing.gapMd,
                ],
                if (d.futureAbsences > 0) ...<Widget>[
                  AppBanner(
                    tone: AppTone.warning,
                    message: l10n.departureFuture(d.futureAbsences),
                  ),
                  AppSpacing.gapMd,
                ],
                if (d.balances.isNotEmpty) ...<Widget>[
                  AppSpacing.gapSm,
                  AppSectionHeader(title: l10n.departureBalance),
                  AppSummaryCard(
                    entries: <AppSummaryEntry>[
                      for (final ({double days, String name}) b in d.balances)
                        AppSummaryEntry(
                          label: b.name,
                          value: context.formatDays(b.days),
                        ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  AppFootnote(l10n.departureBalanceHint),
                ],
              ],
            ),
            if (action.hasError && !action.isLoading) ...<Widget>[
              AppSpacing.gapLg,
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(action.error!, l10n),
              ),
            ],
            AppSpacing.gapLg,
            AppFootnote(l10n.departureHint),
          ],
        );
      },
    );
  }
}
