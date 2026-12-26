import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_reason_sheet.dart';
import 'package:jobely/core/widgets/app_segmented_control.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/presentation/data_request_labels.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';
import 'package:jobely/features/personal_data/presentation/widgets/data_request_card.dart';

/// Demandes de rectification à traiter, puis terminées.
class DataRequestsPage extends ConsumerStatefulWidget {
  const DataRequestsPage({super.key});

  @override
  ConsumerState<DataRequestsPage> createState() => _DataRequestsPageState();
}

class _DataRequestsPageState extends ConsumerState<DataRequestsPage> {
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // L'action échoue ici si la demande vient d'être traitée ailleurs.
    ref.listen(dataRequestControllerProvider, (_, AsyncValue<void> next) {
      if (next.hasError && !next.isLoading) {
        AppFeedback.showError(context, next.error!);
      }
    });
    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.teamPath),
      title: l10n.dataTeamTitle,
      children: <Widget>[
        AppSegmentedControl<bool>(
          segments: <AppSegment<bool>>[
            AppSegment<bool>(value: false, label: l10n.dataToHandle),
            AppSegment<bool>(value: true, label: l10n.dataHandled),
          ],
          selected: _closed,
          onChanged: (bool v) => setState(() => _closed = v),
        ),
        AppSpacing.gapLg,
        AppAsyncView<List<TeamDataRequest>>(
          value: ref.watch(teamDataRequestsProvider(_closed)),
          onRetry: () => ref.invalidate(teamDataRequestsProvider(_closed)),
          isEmpty: (List<TeamDataRequest> all) => all.isEmpty,
          emptyBuilder: (_) => AppEmptyState(
            title: _closed ? l10n.dataHandledEmpty : l10n.dataToHandleEmpty,
          ),
          builder: (BuildContext _, List<TeamDataRequest> all) => Column(
            children: <Widget>[
              for (final TeamDataRequest r in all) ...<Widget>[
                _RequestCard(item: r),
                AppSpacing.gapMd,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.item});

  static const int _answerMaxLength = 500;

  final TeamDataRequest item;

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final DataRequestController controller = ref.read(
      dataRequestControllerProvider.notifier,
    );
    final FileField? field = item.request.field;
    // Demande libre : rien ne change tout seul, la personne lit ce qui a été fait.
    if (field == null) {
      final String? answer = await AppReasonSheet.show(
        context,
        title: l10n.dataMarkHandled,
        message: l10n.dataMarkHandledHint,
        fieldLabel: l10n.dataMarkHandledLabel,
        confirmLabel: l10n.commonConfirm,
        maxLength: _answerMaxLength,
      );
      if (answer != null) await controller.accept(item, answer: answer);
      return;
    }
    final String current =
        field.format(context, item.current) ?? l10n.dataNotSet;
    final String? value = field.format(context, item.request.value);
    final bool ok = await AppDialog.confirm(
      context,
      title: l10n.dataAcceptTitle,
      message: value == null
          ? l10n.dataAcceptClear(item.employeeName, field.label(l10n), current)
          : l10n.dataAcceptMessage(
              item.employeeName,
              field.label(l10n),
              current,
              value,
            ),
      confirmLabel: l10n.dataAccept,
    );
    if (ok) await controller.accept(item);
  }

  Future<void> _refuse(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final DataRequestController controller = ref.read(
      dataRequestControllerProvider.notifier,
    );
    final String? reason = await AppReasonSheet.show(
      context,
      title: l10n.leaveRefuseTitle,
      fieldLabel: l10n.dataRefuseReason,
      confirmLabel: l10n.leaveRefuse,
      maxLength: _answerMaxLength,
      destructive: true,
    );
    if (reason != null) await controller.refuse(item, reason);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final DataRequest r = item.request;
    final bool busy = ref.watch(dataRequestControllerProvider).isLoading;
    final bool canAccept = !item.archived || r.field == null;
    return DataRequestCard(
      request: r,
      employeeName: item.employeeName,
      current: item.current,
      showCurrent: r.status.isOpen,
      actions: <Widget>[
        if (item.canDecide) ...<Widget>[
          if (!canAccept) ...<Widget>[
            AppFootnote.hint(l10n.dataArchivedNote),
            AppSpacing.gapMd,
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.secondary,
                  label: l10n.leaveRefuse,
                  onPressed: busy ? null : () => _refuse(context, ref),
                ),
              ),
              if (canAccept) ...<Widget>[
                AppSpacing.gapMd,
                Expanded(
                  child: AppButton(
                    label: r.field == null
                        ? l10n.dataStatusHandled
                        : l10n.dataAccept,
                    onPressed: busy ? null : () => _accept(context, ref),
                  ),
                ),
              ],
            ],
          ),
        ] else if (r.status.isOpen && item.own)
          AppFootnote.hint(l10n.dataOwnNote),
      ],
    );
  }
}
