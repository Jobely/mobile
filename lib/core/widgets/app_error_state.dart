import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';

/// Ne jamais y passer de détail technique : uniquement un message utilisateur traduit.
class AppErrorState extends StatelessWidget {
  const AppErrorState({this.message, this.onRetry, super.key});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      emoji: '⚠️',
      title: context.l10n.stateErrorTitle,
      message: message ?? context.l10n.stateErrorGeneric,
      actionLabel: onRetry == null ? null : context.l10n.commonRetry,
      onAction: onRetry,
    );
  }
}
