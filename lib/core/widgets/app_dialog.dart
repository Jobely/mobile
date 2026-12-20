import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/utils/context_extensions.dart';

abstract final class AppDialog {
  /// Confirmation d'une action sensible. Retourne `true` si confirmée.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel ?? ctx.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: ctx.colors.error,
                    foregroundColor: ctx.colors.onError,
                  )
                : null,
            child: Text(confirmLabel ?? ctx.l10n.commonConfirm),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
