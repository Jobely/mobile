import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/formatters.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/core/widgets/app_tone.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Rappel tant que la protection demandée par l'entreprise n'est pas active.
class MfaDeadlineBanner extends ConsumerWidget {
  const MfaDeadlineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSession? session = ref.watch(sessionProvider);
    final DateTime? deadline = session?.mfa.deadline;
    if (deadline == null || session!.mfa.enabled || session.billingRestricted) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppBanner(
          tone: AppTone.warning,
          message: context.l10n.mfaDeadlineNotice(context.formatDate(deadline)),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppLink(
            label: context.l10n.mfaEnable,
            onPressed: () => context.push(AppRoutes.mfaPath),
          ),
        ),
      ],
    );
  }
}
