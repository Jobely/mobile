import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_button.dart';
import 'package:jobely/core/widgets/app_dialog.dart';
import 'package:jobely/features/authentication/presentation/providers/auth_providers.dart';

/// Déconnexion avec confirmation (révocation de la session côté serveur).
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppButton(
      variant: AppButtonVariant.secondary,
      label: l10n.signOut,
      icon: Icons.logout_rounded,
      onPressed: () async {
        final bool ok = await AppDialog.confirm(
          context,
          title: l10n.signOutConfirmTitle,
          message: l10n.signOutConfirmMessage,
          confirmLabel: l10n.signOut,
          isDestructive: true,
        );
        if (!ok) return;
        await ref.read(signOutControllerProvider.notifier).submit();
        if (context.mounted) context.go(AppRoutes.welcomePath);
      },
    );
  }
}
