import 'dart:typed_data';

/// Document produit par le serveur (PDF, CSV), à partager depuis l'application.
typedef SharedDocument = ({String name, String mimeType, Uint8List bytes});
