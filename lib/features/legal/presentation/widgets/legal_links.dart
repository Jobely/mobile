import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jobely/app/router/app_routes.dart';
import 'package:jobely/core/theme/app_spacing.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_link.dart';

/// Les deux textes à lire avant de créer un compte.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    children: <Widget>[
      AppLink(
        label: context.l10n.termsTitle,
        onPressed: () => context.push(AppRoutes.termsPath),
      ),
      AppLink(
        label: context.l10n.privacyTitle,
        onPressed: () => context.push(AppRoutes.privacyPath),
      ),
    ],
  );
}
