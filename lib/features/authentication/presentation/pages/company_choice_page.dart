import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/navigation_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_form_page.dart';
import 'package:jobely/core/widgets/app_list.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/authentication/domain/auth_repository.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';
import 'package:jobely/features/authentication/presentation/widgets/sign_in_steps.dart';

/// Dernière étape de la connexion d'une personne qui travaille dans plusieurs
/// entreprises.
class CompanyChoicePage extends ConsumerWidget {
  const CompanyChoicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AsyncValue<void> state = ref.watch(companyChoiceControllerProvider);
    final List<CompanyChoice> companies =
        ref.watch(signInFlowProvider)?.companies ?? const <CompanyChoice>[];

    return AppFormPage(
      onBack: () => context.popOrGo(AppRoutes.loginPath),
      title: l10n.companyChoiceTitle,
      subtitle: l10n.companyChoiceSubtitle,
      children: <Widget>[
        AppListCard(
          children: <Widget>[
            for (final CompanyChoice c in companies)
              AppListRow(
                title: c.name,
                leading: const AppIconBadge(icon: Icons.business_outlined),
                showChevron: true,
                onTap: state.isLoading
                    ? null
                    : () async {
                        final SignInResult? result = await ref
                            .read(companyChoiceControllerProvider.notifier)
                            .withCompany(c.id);
                        if (result != null && context.mounted) {
                          openSignInStep(context, result);
                        }
                      },
              ),
          ],
        ),
        if (state.isLoading) ...<Widget>[
          AppSpacing.gapLg,
          const LinearProgressIndicator(),
        ],
        if (state.hasError && !state.isLoading) ...<Widget>[
          AppSpacing.gapLg,
          AppBanner(
            tone: AppTone.error,
            message: errorMessage(state.error!, l10n),
          ),
        ],
      ],
    );
  }
}
