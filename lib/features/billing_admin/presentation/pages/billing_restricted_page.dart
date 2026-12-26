import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_async_view.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_footnote.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_status_view.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/presentation/widgets/protected_document.dart';
import 'package:jobely/features/billing_admin/domain/billing_models.dart';
import 'package:jobely/features/billing_admin/presentation/providers/billing_admin_providers.dart';
import 'package:jobely/features/personal_data/presentation/widgets/export_my_data.dart';
import 'package:jobely/features/profile/presentation/widgets/sign_out_button.dart';

/// Écran 40 · Accès restreint après un défaut de paiement : les données sont
/// conservées, la régularisation et l'export restent possibles.
class BillingRestrictedPage extends ConsumerWidget {
  const BillingRestrictedPage({super.key});

  String _capability(BuildContext context, RestrictedCapability c) {
    final l10n = context.l10n;
    return switch (c) {
      RestrictedCapability.viewData => l10n.restrictedCapViewData,
      RestrictedCapability.regularize => l10n.restrictedCapRegularize,
      RestrictedCapability.exportData => l10n.restrictedCapExport,
      RestrictedCapability.createEmployees => l10n.restrictedCapCreate,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<BillingRestriction> restriction = ref.watch(
      billingRestrictionProvider,
    );
    final bool busy = ref.watch(billingActionsControllerProvider).isLoading;

    return AppAsyncView<BillingRestriction>(
      value: restriction,
      scaffoldStates: true,
      onRetry: () => ref.invalidate(billingRestrictionProvider),
      builder: (BuildContext _, BillingRestriction r) => AppFormPage(
        centerContent: true,
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppButton(
              label: l10n.restrictedUpdatePayment,
              onPressed: () => context.go(AppRoutes.plansPath),
            ),
            if (r.allows(RestrictedCapability.exportData)) ...<Widget>[
              AppSpacing.gapSm,
              AppButton(
                variant: AppButtonVariant.secondary,
                label: l10n.restrictedExport,
                isLoading: busy,
                onPressed: () async {
                  final bool ok = await ref
                      .read(billingActionsControllerProvider.notifier)
                      .exportData();
                  if (!context.mounted) return;
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.profileExportRequested)),
                    );
                  } else {
                    AppFeedback.showError(
                      context,
                      ref.read(billingActionsControllerProvider).error!,
                    );
                  }
                },
              ),
            ],
            AppSpacing.gapSm,
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.profileExportData,
              isLoading: ref.watch(documentControllerProvider).isLoading,
              onPressed: () => exportMyData(context, ref),
            ),
            AppSpacing.gapSm,
            AppButton(
              variant: AppButtonVariant.tertiary,
              label: l10n.deletionTitle,
              onPressed: () => context.push(AppRoutes.deleteAccountPath),
            ),
            AppSpacing.gapSm,
            const SignOutButton(),
          ],
        ),
        children: <Widget>[
          AppStatusView(
            icon: Icons.warning_amber_rounded,
            tone: AppTone.warning,
            title: l10n.restrictedTitle,
            message: r.graceUntil == null
                ? l10n.restrictedEndedMessage
                : l10n.restrictedMessage(context.formatDate(r.graceUntil!)),
            extra: SizedBox(
              width: double.infinity,
              child: AppListCard(
                children: <Widget>[
                  for (final CapabilityState c in r.capabilities)
                    AppListRow(
                      title: _capability(context, c.capability),
                      trailing: Icon(
                        c.available
                            ? Icons.check_circle_rounded
                            : Icons.lock_outline_rounded,
                        color: c.available
                            ? context.semanticColors.success
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AppSpacing.gapLg,
          AppFootnote(l10n.restrictedNote),
        ],
      ),
    );
  }
}
