import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/personal_data/presentation/widgets/export_my_data.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// L'entreprise va être supprimée : chacun doit pouvoir garder ses données à
/// temps. Vide sinon.
class CompanyDeletionBanner extends ConsumerWidget {
  const CompanyDeletionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSession? session = ref.watch(sessionProvider);
    final CompanyDeletion? deletion = session?.deletion;
    if (deletion == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppBanner(
          tone: AppTone.warning,
          message: l10n.deletionNotice(
            session?.teamName ?? '',
            context.formatDate(deletion.at),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppLink(
            label: deletion.mine ? l10n.deletionCancel : l10n.profileExportData,
            onPressed: () => deletion.mine
                ? context.push(AppRoutes.deleteAccountPath)
                : exportMyData(context, ref),
          ),
        ),
      ],
    );
  }
}
