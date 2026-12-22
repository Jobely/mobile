import 'package:jobely/core/errors/app_failure.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

abstract final class AppFeedback {
  /// Affiche une erreur traduite dans une snackbar (jamais de détail technique).
  static void showError(BuildContext context, Object error) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(errorMessage(error, context.l10n))),
      );
  }
}
