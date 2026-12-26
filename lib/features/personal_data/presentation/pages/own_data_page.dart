import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_badge.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_section_header.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/personal_data/domain/data_request.dart';
import 'package:jobely/features/personal_data/presentation/data_request_labels.dart';
import 'package:jobely/features/personal_data/presentation/providers/personal_data_providers.dart';
import 'package:jobely/features/personal_data/presentation/widgets/data_request_card.dart';

/// Sa fiche, l'information à faire corriger, et l'état de ses demandes.
class OwnDataPage extends ConsumerWidget {
  const OwnDataPage({super.key});

  Future<void> _withdraw(BuildContext context, WidgetRef ref, String id) async {
    final bool ok = await ref
        .read(dataRequestControllerProvider.notifier)
        .withdraw(id);
    if (!ok && context.mounted) {
      final Object? error = ref.read(dataRequestControllerProvider).error;
      if (error != null) AppFeedback.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bool busy = ref.watch(dataRequestControllerProvider).isLoading;
    void open(String field) =>
        context.push(AppRoutes.newDataRequestLocation(field));
    return AppAsyncView<OwnDataRequests>(
      value: ref.watch(ownDataRequestsProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(ownDataRequestsProvider),
      builder: (BuildContext context, OwnDataRequests data) => AppFormPage(
        onBack: () => context.popOrGo(AppRoutes.profilePath),
        title: l10n.profileRectification,
        subtitle: l10n.dataOwnIntro,
        children: <Widget>[
          AppSectionHeader(title: l10n.dataFileTitle),
          AppListCard(
            children: <Widget>[
              for (final FileField f in FileField.values)
                if (data.isPending(f))
                  AppListRow(
                    title: f.label(l10n),
                    subtitle:
                        f.format(context, data.file[f]) ?? l10n.dataNotSet,
                    trailing: AppBadge(
                      label: l10n.dataStatusPending,
                      tone: AppTone.warning,
                    ),
                  )
                else
                  AppListRow(
                    title: f.label(l10n),
                    subtitle:
                        f.format(context, data.file[f]) ?? l10n.dataNotSet,
                    showChevron: true,
                    onTap: () => open(f.name),
                  ),
              AppListRow(
                title: l10n.dataFieldOther,
                subtitle: l10n.dataFieldOtherHint,
                showChevron: true,
                onTap: () => open(AppRoutes.otherData),
              ),
            ],
          ),
          AppSpacing.gapXl,
          AppSectionHeader(title: l10n.dataMyRequests),
          if (data.items.isEmpty) AppFootnote.hint(l10n.dataMyRequestsEmpty),
          for (final DataRequest r in data.items) ...<Widget>[
            DataRequestCard(
              request: r,
              actions: <Widget>[
                if (r.status.isOpen)
                  AppButton(
                    variant: AppButtonVariant.secondary,
                    label: l10n.leaveWithdraw,
                    onPressed: busy
                        ? null
                        : () => _withdraw(context, ref, r.id),
                  ),
              ],
            ),
            AppSpacing.gapMd,
          ],
        ],
      ),
    );
  }
}
