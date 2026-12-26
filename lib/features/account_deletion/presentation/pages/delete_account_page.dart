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
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/account_deletion/domain/account_deletion.dart';
import 'package:jobely/features/account_deletion/presentation/providers/account_deletion_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';
import 'package:jobely/features/authentication/presentation/widgets/protected_document.dart';
import 'package:jobely/features/personal_data/presentation/widgets/export_my_data.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Suppression de son compte, exigée par Google Play et l'App Store. Tout ce
/// qu'elle entraîne est écrit avant le mot de passe ; le serveur en décide.
class DeleteAccountPage extends ConsumerWidget {
  const DeleteAccountPage({super.key});

  void _leave(BuildContext context) => context.popOrGo(AppRoutes.profilePath);

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AccountDeletion shown,
  ) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String done = context.l10n.deletionDone;
    final bool ok = await runWithPassword(
      context,
      always: true,
      action: () =>
          ref.read(accountDeletionControllerProvider.notifier).request(shown),
      failure: () => ref.read(accountDeletionControllerProvider).error,
    );
    if (!ok || shown.withCompany) return;
    messenger.showSnackBar(SnackBar(content: Text(done)));
    if (context.mounted) context.go(AppRoutes.welcomePath);
  }

  List<String> _effects(
    BuildContext context,
    AccountDeletion d,
    String company,
  ) {
    final l10n = context.l10n;
    if (!d.withCompany) {
      return <String>[
        l10n.deletionAccountErased,
        l10n.deletionAccountKept(company),
        l10n.deletionAccountNotified,
        l10n.deletionAccountFinal,
      ];
    }
    final bool invoices = d.companies.any(
      (DeletedCompany c) => c.keepsInvoices,
    );
    return <String>[
      l10n.deletionCompanyDelay(d.days),
      l10n.deletionCompanyNotified,
      l10n.deletionCompanyErased,
      if (invoices) l10n.deletionCompanyInvoices,
      l10n.deletionCompanyPayments,
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(accountDeletionControllerProvider);
    final bool exporting = ref.watch(documentControllerProvider).isLoading;
    final AppSession? session = ref.watch(sessionProvider);

    return AppAsyncView<AccountDeletion>(
      value: ref.watch(accountDeletionProvider),
      scaffoldStates: true,
      onRetry: () => ref.invalidate(accountDeletionProvider),
      builder: (BuildContext _, AccountDeletion d) {
        final DateTime? plannedAt = d.plannedAt;
        final String names = d.companies
            .map((DeletedCompany c) => c.name)
            .join(', ');
        return AppFormPage(
          onBack: () => _leave(context),
          title: plannedAt != null
              ? l10n.deletionPlannedTitle
              : d.withCompany
              ? l10n.deletionCompanyTitle(names)
              : l10n.deletionTitle,
          subtitle: plannedAt != null
              ? l10n.deletionPlannedText(names, context.formatDate(plannedAt))
              : d.withCompany
              ? l10n.deletionCompanyText(
                  d.companies.fold(
                    0,
                    (int n, DeletedCompany c) => n + c.people,
                  ),
                )
              : null,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (plannedAt != null)
                AppButton(
                  label: l10n.deletionCancel,
                  isLoading: state.isLoading,
                  onPressed: () => ref
                      .read(accountDeletionControllerProvider.notifier)
                      .cancel(),
                )
              else
                AppButton(
                  variant: AppButtonVariant.destructive,
                  label: d.withCompany
                      ? l10n.deletionSchedule
                      : l10n.deletionTitle,
                  isLoading: state.isLoading,
                  onPressed: () => _delete(context, ref, d),
                ),
              AppSpacing.gapSm,
              AppButton(
                variant: AppButtonVariant.tertiary,
                label: l10n.profileExportData,
                isLoading: exporting,
                onPressed: () => exportMyData(context, ref),
              ),
            ],
          ),
          children: <Widget>[
            if (state.hasError && !state.isLoading) ...<Widget>[
              AppBanner(
                tone: AppTone.error,
                message: errorMessage(state.error!, l10n),
              ),
              AppSpacing.gapLg,
            ],
            if (plannedAt == null)
              AppCard(
                child: Column(
                  children: <Widget>[
                    for (final (int i, String effect) in _effects(
                      context,
                      d,
                      session?.teamName ?? '',
                    ).indexed) ...<Widget>[
                      if (i > 0) AppSpacing.gapMd,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text('•'),
                          AppSpacing.gapSm,
                          Expanded(child: Text(effect)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
