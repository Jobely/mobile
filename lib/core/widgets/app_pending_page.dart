import 'package:material_ui/material_ui.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/widgets/app_empty_state.dart';

/// Écran d'attente pour une destination dont le module n'est pas encore développé.
/// À remplacer route par route au fil des modules.
class AppPendingPage extends StatelessWidget {
  const AppPendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: AppEmptyState(
        emoji: '🚧',
        title: context.l10n.pendingFeatureTitle,
        message: context.l10n.pendingFeatureMessage,
      ),
    );
  }
}
