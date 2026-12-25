import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobely/core/domain/shared_document.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Ouvre la feuille de partage du téléphone. [origin] : position du bouton,
/// exigée par l'iPad.
typedef ShareDocument = Future<void> Function(
  SharedDocument document,
  Rect? origin,
);

/// Remplacé dans les tests.
final Provider<ShareDocument> shareDocumentProvider = Provider<ShareDocument>(
  (Ref ref) => DocumentSharer.share,
);

/// Un document de paie ne reste pas dans le téléphone : la copie nécessaire au
/// partage est effacée au partage suivant et à chaque lancement.
abstract final class DocumentSharer {
  static Future<void> share(SharedDocument document, Rect? origin) async {
    await clear();
    final Directory folder = await _folder();
    await folder.create(recursive: true);
    final File file = File('${folder.path}/${document.name}');
    await file.writeAsBytes(document.bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: document.mimeType)],
        sharePositionOrigin: origin,
      ),
    );
  }

  static Future<void> clear() async {
    final Directory temp = await getTemporaryDirectory();
    for (final Directory d in <Directory>[
      await _folder(),
      Directory('${temp.path}/share_plus'), // copie du module de partage
    ]) {
      if (d.existsSync()) await d.delete(recursive: true);
    }
  }

  static Future<Directory> _folder() async =>
      Directory('${(await getTemporaryDirectory()).path}/documents');
}
