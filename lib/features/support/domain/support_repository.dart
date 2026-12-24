import 'package:jobely/features/support/domain/support_models.dart';

abstract interface class SupportRepository {
  Future<ContactInfo> loadContactInfo();

  /// Ouvre la messagerie de l'appareil avec le message prêt à envoyer.
  /// L'application ne sait pas s'il est envoyé. `false` = aucune messagerie.
  Future<bool> openMessage(ContactMessage message);
}
