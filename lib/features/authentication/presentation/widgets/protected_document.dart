import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:jobely/core/providers/async_action_notifier.dart';
import 'package:jobely/core/utils/context_extensions.dart';
import 'package:jobely/core/utils/document_sharer.dart';
import 'package:jobely/core/utils/feedback.dart';
import 'package:jobely/features/authentication/presentation/widgets/confirm_password_dialog.dart';

/// Documents préparés par le serveur. À part des autres actions : un échec ne
/// concerne pas ce que la page affiche.
class DocumentController extends AsyncActionNotifier {
  Object? get failure => state.error;

  /// `null` en cas d'échec.
  Future<SharedDocument?> load(Future<SharedDocument> Function() load) =>
      run<SharedDocument>(load);
}

final AsyncNotifierProvider<DocumentController, void>
documentControllerProvider =
    AsyncNotifierProvider.autoDispose<DocumentController, void>(
      DocumentController.new,
    );

/// Demande le document au serveur, puis ouvre la feuille de partage.
/// [alwaysAskPassword] : voir [runWithPassword].
Future<void> shareProtectedDocument(
  BuildContext context,
  WidgetRef ref,
  Future<SharedDocument> Function(String lang) load, {
  bool alwaysAskPassword = false,
}) async {
  final DocumentController controller = ref.read(
    documentControllerProvider.notifier,
  );
  final ShareDocument share = ref.read(shareDocumentProvider);
  final String lang = context.l10n.localeName;
  final RenderObject? box = context.findRenderObject();
  final Rect? origin = box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  bool requested = false;
  SharedDocument? document;
  final bool ok = await runWithPassword(
    context,
    always: alwaysAskPassword,
    action: () async {
      requested = true;
      document = await controller.load(() => load(lang));
      return document != null;
    },
    failure: () => controller.failure,
  );
  if (!ok) {
    // Mot de passe annulé : rien n'a été demandé, donc rien n'a échoué.
    final Object? error = requested ? controller.failure : null;
    if (error != null && context.mounted) {
      AppFeedback.showError(context, error);
    }
    return;
  }
  try {
    await share(document!, origin);
  } on Exception catch (e) {
    if (context.mounted) AppFeedback.showError(context, e);
  }
}
