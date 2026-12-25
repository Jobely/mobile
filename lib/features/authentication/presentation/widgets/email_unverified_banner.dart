import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/constants/app_permissions.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_banner.dart';
import 'package:jobely/core/widgets/app_link.dart';
import 'package:jobely/features/session/domain/app_session.dart';
import 'package:jobely/features/session/presentation/session_provider.dart';

/// Rappel tant que l'adresse n'est pas vérifiée ; vide sinon.
class EmailUnverifiedBanner extends ConsumerWidget {
  const EmailUnverifiedBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSession? session = ref.watch(sessionProvider);
    if (session == null || session.emailVerified || session.billingRestricted) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppBanner(
          message: session.can(AppPermissions.employeesCreate)
              ? context.l10n.emailUnverifiedInvite(session.email)
              : context.l10n.emailUnverifiedNotice(session.email),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppLink(
            label: context.l10n.emailUnverifiedAction,
            onPressed: () => context.push(AppRoutes.verifyEmailPath),
          ),
        ),
      ],
    );
  }
}
